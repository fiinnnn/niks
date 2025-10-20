{
  lib,
  namespace,
  ...
}:
with lib.${namespace}; {
  niks = {
    collections = {
      common = enabled;
      workstation = enabled;
    };
  };
}
