import tomllib
from pathlib import Path

from .flake import FLAKE_INPUTS

Inputs = dict[str, bool]


def validate_host_inputs(inputs: dict) -> bool:
    """Validate the host's inputs TOML data"""
    for key, value in inputs.items():
        if key not in FLAKE_INPUTS:
            raise ValueError(f"Host input '{key}' was not found in the flake's inputs")
        if not isinstance(value, bool):
            raise TypeError(f"Host input value for '{key}' must be a boolean")
    return True


def load_host_inputs(path: Path) -> Inputs:
    """Load the host's inputs from a TOML file and validate them"""
    with open(path, "rb") as f:
        data = tomllib.load(f)
        if not validate_host_inputs(data):
            raise ValueError("Invalid host inputs in the configuration file")
        return data
