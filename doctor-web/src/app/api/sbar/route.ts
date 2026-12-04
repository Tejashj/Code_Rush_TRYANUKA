import { NextRequest, NextResponse } from 'next/server';
import { buildRuleBasedSbarBrief } from '@/lib/clinical/thresholds';

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { patient, latestVitals, forecast, epdsScore, selfHarmFlag, prescriptions, triggeredSos } = body;

    const geminiKey = process.env.GEMINI_API_KEY;
    const groqKey = process.env.GROQ_API_KEY;

    const prompt = `Generate a concise 4-field clinical SBAR JSON object (keys: situation, background, assessment, recommendation) for maternal patient ${patient.fullName} (${patient.gestationalWeek}w GA, ${patient.phcCenter}). BP: ${patient.latestSystolicBp}/${patient.latestDiastolicBp} mmHg, HR: ${patient.latestHeartRate} bpm, SpO2: ${patient.latestSpo2}%, Hb: ${patient.latestHbGdl} g/dL, EPDS: ${epdsScore ?? patient.latestEpdsScore}.`;

    if (geminiKey) {
      try {
        const res = await fetch(
          `https://generativelanguage.googleapis.com/v1beta/models/${process.env.GEMINI_MODEL || 'gemini-2.0-flash'}:generateContent?key=${geminiKey}`,
          {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              contents: [{ parts: [{ text: prompt }] }],
              generationConfig: { responseMimeType: 'application/json' },
            }),
          }
        );
        if (res.ok) {
          const data = await res.json();
          const text = data?.candidates?.[0]?.content?.parts?.[0]?.text;
          if (text) {
            const parsed = JSON.parse(text);
            return NextResponse.json({
              ...parsed,
              source: 'Gemini',
              generatedAt: new Date().toISOString(),
            });
          }
        }
      } catch {
        // Fall through to Groq or Rule-Based
      }
    }

    if (groqKey) {
      try {
        const res = await fetch('https://api.groq.com/openai/v1/chat/completions', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${groqKey}`,
          },
          body: JSON.stringify({
            model: process.env.GROQ_MODEL || 'llama-3.3-70b-versatile',
            response_format: { type: 'json_object' },
            messages: [{ role: 'user', content: prompt }],
          }),
        });
        if (res.ok) {
          const data = await res.json();
          const text = data?.choices?.[0]?.message?.content;
          if (text) {
            const parsed = JSON.parse(text);
            return NextResponse.json({
              ...parsed,
              source: 'Groq',
              generatedAt: new Date().toISOString(),
            });
          }
        }
      } catch {
        // Fall through to Rule-Based
      }
    }

    const fallback = buildRuleBasedSbarBrief({
      patient,
      latestVitals,
      forecast,
      epdsScore,
      selfHarmFlag,
      prescriptions,
      triggeredSos,
    });
    return NextResponse.json(fallback);
  } catch {
    return NextResponse.json({ error: 'Invalid SBAR request' }, { status: 400 });
  }
}
