"""SBDE recommendation engine (rule + score hybrid)."""

from __future__ import annotations

from dataclasses import dataclass
from statistics import mean


@dataclass
class RecommendationResult:
    label: str
    confidence: float
    expected_drop_window_days: int | None
    rationale: dict


def _safe_mean(values: list[float]) -> float:
    return mean(values) if values else 0.0


def generate_recommendation(
    current_price: float,
    historical_prices: list[float],
    sale_cycle_days: int | None,
    discount_frequency_score: float,
    volatility_score: float,
) -> RecommendationResult:
    if not historical_prices:
        return RecommendationResult(
            label="WAIT_FOR_DATA",
            confidence=0.3,
            expected_drop_window_days=None,
            rationale={"reason": "insufficient_history"},
        )

    lowest = min(historical_prices)
    avg_price = _safe_mean(historical_prices)
    gap_from_lowest_pct = max(0.0, (current_price - lowest) / max(lowest, 1.0) * 100)
    below_avg = current_price < avg_price

    great_deal_score = 0.0
    great_deal_score += 35 if gap_from_lowest_pct <= 5 else max(0, 25 - gap_from_lowest_pct)
    great_deal_score += 20 if below_avg else 0
    great_deal_score += discount_frequency_score * 20
    great_deal_score += max(0.0, 20 - volatility_score * 10)

    wait_score = 0.0
    wait_score += min(35, gap_from_lowest_pct)
    wait_score += 15 if sale_cycle_days and sale_cycle_days <= 21 else 0
    wait_score += volatility_score * 20

    if great_deal_score >= 65:
        label = "GREAT_DEAL_DETECTED"
        confidence = min(0.98, great_deal_score / 100)
    elif wait_score > great_deal_score:
        label = "WAIT_FOR_BETTER_PRICE"
        confidence = min(0.95, wait_score / 100)
    else:
        label = "BUY_NOW"
        confidence = min(0.95, great_deal_score / 100)

    return RecommendationResult(
        label=label,
        confidence=round(confidence, 2),
        expected_drop_window_days=sale_cycle_days,
        rationale={
            "current_price": current_price,
            "lowest_historical_price": lowest,
            "average_price": round(avg_price, 2),
            "gap_from_lowest_pct": round(gap_from_lowest_pct, 2),
            "discount_frequency_score": discount_frequency_score,
            "volatility_score": volatility_score,
            "great_deal_score": round(great_deal_score, 2),
            "wait_score": round(wait_score, 2),
        },
    )
