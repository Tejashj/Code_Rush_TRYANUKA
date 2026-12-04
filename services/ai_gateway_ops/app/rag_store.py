from __future__ import annotations

import hashlib
import math
import re
from typing import Optional

from qdrant_client import QdrantClient
from qdrant_client.models import (
    Distance,
    FieldCondition,
    Filter,
    MatchValue,
    PointStruct,
    VectorParams,
)

from .config import Settings, get_settings
from .schemas import GuidelineMatch, GuidelineQueryResponse

_VECTOR_DIM = 64

_CURATED_GUIDELINES: list[dict[str, str]] = [
    {
        "id": "who-preeclampsia-bp",
        "source": "WHO Maternal Care Guidelines",
        "title": "Hypertensive Disorders & Severe Preeclampsia Escalation",
        "content": (
            "BP >= 140/90 mmHg in pregnancy requires urgent clinical evaluation. "
            "Severe hypertension (BP >= 160/110 mmHg) or neurological signs (headache, "
            "blurred vision, epigastric pain) mandate P0 escalation, Magnesium Sulfate "
            "(MgSO4) seizure prophylaxis, and antihypertensive stabilization."
        ),
        "trimester": "3",
        "condition": "preeclampsia",
        "language": "en",
    },
    {
        "id": "nhm-anemia-iron-sucrose",
        "source": "NHM Anemia Mukt Bharat",
        "title": "Maternal Anemia & IV Iron Sucrose Referral Thresholds",
        "content": (
            "Moderate anemia (Hb 7.0 to 9.9 g/dL) in second or third trimester: initiate "
            "parenteral IV Iron Sucrose protocol at PHC/CHC. Severe anemia (Hb < 7.0 g/dL) "
            "requires immediate P0/P1 tertiary referral for packed red blood cell readiness."
        ),
        "trimester": "2",
        "condition": "anemia",
        "language": "en",
    },
    {
        "id": "dipsi-gdm-criteria",
        "source": "DIPSI Gestational Diabetes Guidelines",
        "title": "DIPSI 75g Non-Fasting OGTT & Pregnancy Glycemic Targets",
        "content": (
            "DIPSI single-step 75g oral glucose tolerance test: 2-hour plasma glucose >= 140 mg/dL "
            "diagnoses Gestational Diabetes Mellitus (GDM). Pregnancy monitoring targets: "
            "Fasting < 95 mg/dL and 2-hour Postprandial < 120 mg/dL with Chiguru low-GI MNT or insulin."
        ),
        "trimester": "2",
        "condition": "gdm",
        "language": "en",
    },
    {
        "id": "who-fetal-distress-pph",
        "source": "WHO Intrapartum & PPH Guidelines",
        "title": "Fetal Bradycardia & PPH Compensatory Reserve Thresholds",
        "content": (
            "Baseline fetal heart rate (FHR) < 110 bpm or Compensatory Reserve Score < 35 "
            "indicates critical decompensation risk; trigger immediate P0 obstetric emergency "
            "response, uterotonic/oxytocin readiness, and O-negative blood bank verification."
        ),
        "trimester": "3",
        "condition": "pph",
        "language": "en",
    },
    {
        "id": "karnataka-thayi-pmmvy",
        "source": "Karnataka Thayi Card & PMMVY Welfare Rules",
        "title": "Thayi Card ANC Registration, PMMVY Benefit & JSSK 108 Transport",
        "content": (
            "Every pregnant woman in Karnataka receives a Thayi Card for free ANC checkups, "
            "IFA/calcium, and JSSK 108 ambulance transport. Eligible first-time mothers receive "
            "Rs. 5,000 under Pradhan Mantri Matru Vandana Yojana (PMMVY) linked to RCH ID."
        ),
        "trimester": "1",
        "condition": "welfare",
        "language": "en",
    },
    {
        "id": "karnataka-thayi-kn",
        "source": "Karnataka Thayi Card (Kannada)",
        "title": "ತಾಯಿ ಕಾರ್ಡ್ ಮತ್ತು PMMVY ಮಾತೃ ವಂದನಾ ಯೋಜನೆ",
        "content": (
            "ಕರ್ನಾಟಕದಲ್ಲಿ ಪ್ರತಿಯೊಬ್ಬ ಗರ್ಭಿಣಿ ತಾಯಿಗೂ ತಾಯಿ ಕಾರ್ಡ್ ಮೂಲಕ ಉಚಿತ ಎಎನ್‌ಸಿ ತಪಾಸಣೆ, "
            "108 ಆಂಬ್ಯುಲೆನ್ಸ್ ಸೇವೆ ಮತ್ತು PMMVY ಅಡಿಯಲ್ಲಿ ರೂ. 5,000 ಸಹಾಯಧನ ಲಭ್ಯವಿದೆ."
        ),
        "trimester": "1",
        "condition": "welfare",
        "language": "kn",
    },
]


def _embed_text(text: str) -> list[float]:
    """Deterministic 64-d hashed token embedding for zero-dependency Qdrant indexing."""
    vec = [0.0] * _VECTOR_DIM
    tokens = re.findall(r"[\w\u0c80-\u0cff]+", text.lower())
    if not tokens:
        vec[0] = 1.0
        return vec
    for tok in tokens:
        digest = hashlib.blake2b(tok.encode("utf-8"), digest_size=8).digest()
        idx = int.from_bytes(digest[:4], "little") % _VECTOR_DIM
        sign = 1.0 if (digest[4] % 2 == 0) else -1.0
        vec[idx] += sign
    norm = math.sqrt(sum(v * v for v in vec)) or 1.0
    return [v / norm for v in vec]


def _keyword_overlap_boost(query: str, document_text: str) -> float:
    q_tokens = set(re.findall(r"[\w\u0c80-\u0cff]+", query.lower()))
    if not q_tokens:
        return 0.0
    d_tokens = set(re.findall(r"[\w\u0c80-\u0cff]+", document_text.lower()))
    overlap = len(q_tokens & d_tokens)
    return min(0.35, overlap * 0.08)


class HybridGuidelineStore:
    """Stack #2: Qdrant-backed Hybrid RAG store for WHO, NHM, DIPSI, & Thayi rules."""

    def __init__(self, settings: Optional[Settings] = None) -> None:
        self.settings = settings or get_settings()
        self.collection_name = self.settings.qdrant_collection
        if self.settings.qdrant_url:
            self.client = QdrantClient(
                url=self.settings.qdrant_url,
                api_key=self.settings.qdrant_api_key or None,
            )
        else:
            self.client = QdrantClient(":memory:")
        self._ensure_indexed()

    def _ensure_indexed(self) -> None:
        collections = [c.name for c in self.client.get_collections().collections]
        if self.collection_name not in collections:
            self.client.create_collection(
                collection_name=self.collection_name,
                vectors_config=VectorParams(size=_VECTOR_DIM, distance=Distance.COSINE),
            )
            points = [
                PointStruct(
                    id=idx + 1,
                    vector=_embed_text(
                        f"{item['source']} {item['title']} {item['content']} {item['condition']}"
                    ),
                    payload=item,
                )
                for idx, item in enumerate(_CURATED_GUIDELINES)
            ]
            self.client.upsert(collection_name=self.collection_name, points=points)

    def search(
        self,
        *,
        query: str,
        trimester: Optional[str] = None,
        condition: Optional[str] = None,
        language: Optional[str] = None,
        limit: int = 4,
    ) -> GuidelineQueryResponse:
        must_conditions: list[FieldCondition] = []
        if trimester:
            must_conditions.append(
                FieldCondition(key="trimester", match=MatchValue(value=str(trimester)))
            )
        if condition:
            must_conditions.append(
                FieldCondition(key="condition", match=MatchValue(value=condition.lower()))
            )
        if language:
            must_conditions.append(
                FieldCondition(key="language", match=MatchValue(value=language.lower()))
            )

        q_filter = Filter(must=must_conditions) if must_conditions else None
        hits = self.client.query_points(
            collection_name=self.collection_name,
            query=_embed_text(query),
            query_filter=q_filter,
            limit=max(1, min(limit, 10)),
        ).points

        matches: list[GuidelineMatch] = []
        for hit in hits:
            payload = hit.payload or {}
            full_text = f"{payload.get('title', '')} {payload.get('content', '')}"
            hybrid_score = min(
                1.0,
                max(0.0, float(hit.score)) + _keyword_overlap_boost(query, full_text),
            )
            matches.append(
                GuidelineMatch(
                    id=str(payload.get("id", hit.id)),
                    source=str(payload.get("source", "")),
                    title=str(payload.get("title", "")),
                    content=str(payload.get("content", "")),
                    trimester=str(payload.get("trimester", "")),
                    condition=str(payload.get("condition", "")),
                    language=str(payload.get("language", "en")),
                    score=round(hybrid_score, 4),
                )
            )

        matches.sort(key=lambda m: m.score, reverse=True)
        return GuidelineQueryResponse(
            query=query,
            filters={
                "trimester": trimester,
                "condition": condition,
                "language": language,
            },
            matches=matches,
        )
