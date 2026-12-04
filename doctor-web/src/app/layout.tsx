import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Chiguru PHC Doctor Command Center',
  description: 'Maternal & Fetal Healthcare Real-Time Clinical Command Center',
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className="bg-[#F7F9FC] font-sans text-[#172B4D] antialiased selection:bg-[#2563EB]/15 selection:text-[#172B4D]">
        {children}
      </body>
    </html>
  );
}
