# Fast-path rule engine (fixture for spec-claim-check tests)
RULE3_SATURATION_HEIGHT_FLOOR = 0.85  # the only threshold still hardcoded here


def run_rules(sample, thresholds):
    return sample.height >= max(RULE3_SATURATION_HEIGHT_FLOOR, thresholds["rule3"])
