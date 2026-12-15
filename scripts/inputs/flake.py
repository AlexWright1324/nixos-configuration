import json
import subprocess


def get_flake_inputs():
    """Get the inputs of a Nix flake at the given path"""
    try:
        result = subprocess.run(
            ["nix", "flake", "show", "--json"],
            stdout=subprocess.PIPE,
            text=True,
            check=True,
        )
        flake_data = json.loads(result.stdout)
        return flake_data.get("inputs", {})
    except subprocess.CalledProcessError as e:
        raise RuntimeError(f"Failed to get flake inputs: {e.stderr}") from e
    except json.JSONDecodeError as e:
        raise ValueError(f"Failed to parse flake JSON output: {e}") from e

def get_host_inputs(host):
    """Get the inputs of a Nix flake for a specific host"""
    try:
        result = subprocess.run(
            ["nix", "flake", "show", "--json"],
            stdout=subprocess.PIPE,
            text=True,
            check=True,
        )
        flake_data = json.loads(result.stdout)
        host_inputs = flake_data.get("inputs", {}).get(host, {})
        return host_inputs
    except subprocess.CalledProcessError as e:
        raise RuntimeError(f"Failed to get flake inputs for host {host}: {e.stderr}") from e
    except json.JSONDecodeError as e:
        raise ValueError(f"Failed to parse flake JSON output for host {host}: {e}") from e

FLAKE_INPUTS = get_flake_inputs()
