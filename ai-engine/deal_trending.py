"""Community deal radar trend scoring."""


def trend_score(
    watcher_count: int,
    price_drop_velocity: float,
    purchase_intent_score: float,
    recommendation_boost: float,
) -> float:
    """
    Returns score in [0,100].

    watcher_count: number of unique trackers in last 24h
    price_drop_velocity: percent drop/day
    purchase_intent_score: normalized [0,1]
    recommendation_boost: [0,1] (e.g. GREAT_DEAL gives 1.0)
    """
    watcher_component = min(30.0, watcher_count ** 0.5 * 2)
    drop_component = min(30.0, max(0.0, price_drop_velocity) * 6)
    intent_component = min(25.0, max(0.0, purchase_intent_score) * 25)
    rec_component = min(15.0, max(0.0, recommendation_boost) * 15)

    return round(min(100.0, watcher_component + drop_component + intent_component + rec_component), 2)
