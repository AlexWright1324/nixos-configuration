{ pkgs, ... }:
{
  inputs = pkgs.writeShellScriptBin "inputs" ''
    # Append the parent folder containing "inputs" into Python's lookup path
    export PYTHONPATH="${./.}:$PYTHONPATH"

    # Execute the package using module syntax rather than direct path execution
    exec ${pkgs.python3}/bin/python3 -m inputs "$@"
  '';
}
