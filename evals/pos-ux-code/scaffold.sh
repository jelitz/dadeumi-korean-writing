#!/usr/bin/env bash
# Creates a small React screen with user-facing strings for the pos-ux-code eval.
set -euo pipefail

mkdir -p src/pages src/locales

cat > src/pages/ReservationList.tsx <<'EOF'
import { useEffect, useState } from "react";
import { fetchReservations, Reservation } from "../api/reservations";

export function ReservationList() {
  const [items, setItems] = useState<Reservation[] | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    fetchReservations()
      .then(setItems)
      .catch(() => setError(true));
  }, []);

  if (error) {
    return (
      <div role="alert">
        <p>오류가 발생했습니다.</p>
        <button onClick={() => window.location.reload()}>확인</button>
      </div>
    );
  }

  if (items === null) {
    return <p aria-label="로딩">시스템이 데이터를 처리하고 있습니다.</p>;
  }

  if (items.length === 0) {
    return (
      <div>
        <p>예약 내역이 존재하지 않습니다.</p>
        <a href="/search">검색하러 가기</a>
      </div>
    );
  }

  return (
    <ul>
      {items.map((r) => (
        <li key={r.id}>
          <span>{r.placeName}</span>
          <button title="취소" onClick={() => r.cancel()}>
            예약 취소를 진행하시겠습니까? 취소하지 않으면 혜택을 놓칠 수 있습니다.
          </button>
        </li>
      ))}
    </ul>
  );
}
EOF

cat > src/locales/ko.json <<'EOF'
{
  "reservationList.title": "나의 예약 리스트",
  "reservationList.empty": "예약 내역이 존재하지 않습니다.",
  "reservationList.error": "오류가 발생했습니다.",
  "reservationList.loading": "시스템이 데이터를 처리하고 있습니다.",
  "reservationList.retry": "확인",
  "reservationList.cancelDone": "예약 취소가 정상적으로 완료 처리되었습니다. 기분 좋은 하루 되세요!"
}
EOF
