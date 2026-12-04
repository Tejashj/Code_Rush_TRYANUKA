'use client';

import React, { useRef } from 'react';
import { Canvas, useFrame } from '@react-three/fiber';
import { OrbitControls } from '@react-three/drei';
import * as THREE from 'three';
import { FetalPresentation } from '@/types/chiguru';

interface FetalMeshProps {
  gestationalWeeks: number;
  uterineOpacity: number;
  presentation: FetalPresentation;
  showIntergrowthGhost: boolean;
}

function FetalScene({
  gestationalWeeks,
  uterineOpacity,
  presentation,
  showIntergrowthGhost,
}: FetalMeshProps) {
  const groupRef = useRef<THREE.Group>(null);
  const scale = 0.55 + ((gestationalWeeks - 20) / 20) * 0.45;

  const rotationZ =
    presentation === 'Cephalic' ? Math.PI : presentation === 'Breech' ? 0 : Math.PI / 2;

  useFrame((_, delta) => {
    if (groupRef.current) {
      groupRef.current.rotation.y += delta * 0.25;
    }
  });

  return (
    <>
      <ambientLight intensity={0.8} />
      <directionalLight position={[4, 6, 4]} intensity={1.1} />
      <group ref={groupRef}>
        <mesh>
          <sphereGeometry args={[1.65, 32, 32]} />
          <meshStandardMaterial
            color="#e11d48"
            transparent
            opacity={uterineOpacity}
            wireframe={uterineOpacity < 0.25}
            depthWrite={false}
          />
        </mesh>

        {showIntergrowthGhost && (
          <mesh scale={0.85}>
            <capsuleGeometry args={[0.42, 0.72, 12, 24]} />
            <meshBasicMaterial color="#247BA0" wireframe transparent opacity={0.4} />
          </mesh>
        )}

        <group scale={scale} rotation={[0, 0, rotationZ]}>
          <mesh position={[0, -0.15, 0]}>
            <capsuleGeometry args={[0.4, 0.65, 16, 24]} />
            <meshStandardMaterial color="#fda4af" roughness={0.4} />
          </mesh>
          <mesh position={[0, 0.55, 0.08]}>
            <sphereGeometry args={[0.34, 24, 24]} />
            <meshStandardMaterial color="#fecdd3" roughness={0.35} />
          </mesh>
        </group>
      </group>
      <OrbitControls enableZoom enablePan={false} />
    </>
  );
}

export function FetalWomb3DViewport(props: FetalMeshProps) {
  return (
    <div className="h-64 w-full overflow-hidden rounded-xl border border-[#E5ECF3] bg-[#0B192C]">
      <Canvas camera={{ position: [0, 0, 4.2], fov: 45 }}>
        <FetalScene {...props} />
      </Canvas>
    </div>
  );
}
