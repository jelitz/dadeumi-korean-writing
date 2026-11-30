---
allowed_tools: [Read, Skill]
max_turns: 3
runs: 5
tags: [trigger]
---

이 검색 결과 목록 컴포넌트에 로딩 상태와 빈 상태를 추가해 줘.

```tsx
import { useEffect, useState } from "react";
import { searchPlaces, Place } from "../api/places";

export function SearchResultList({ query }: { query: string }) {
  const [places, setPlaces] = useState<Place[]>([]);

  useEffect(() => {
    searchPlaces(query).then(setPlaces);
  }, [query]);

  return (
    <ul>
      {places.map((p) => (
        <li key={p.id}>
          <strong>{p.name}</strong>
          <span>{p.address}</span>
        </li>
      ))}
    </ul>
  );
}
```
