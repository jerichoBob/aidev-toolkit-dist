# Batch runner (fixture): three of four thresholds come from analyte_configs
def load_thresholds(analyte_configs, analyte):
    cfg = analyte_configs[analyte]
    return {"rule1": cfg["rule1"], "rule2": cfg["rule2"], "rule3": cfg["rule3"]}
