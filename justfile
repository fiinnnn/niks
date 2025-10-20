_default:
    @just --list

# Check flake
check:
    nix flake check

extra_files_dir := `mktemp -d`
bw_session_file := justfile_directory() / ".bw-session"

# Set up new host with nixos-anywhere
setup system host: (_setup-extra-files system) && _cleanup-extra-files
    # Running nixos-anywhere
    nixos-anywhere \
        --extra-files {{ extra_files_dir }} \
        --flake {{ justfile_directory() }}#{{ system }} \
        {{ host }}

# Build and run vm to test configuration
vm system: (_cleanup-vm-image system)
  # Building vm
  nom build .#nixosConfigurations.{{ system }}.config.system.build.vm
  # Running vm
  @./result/bin/run-{{ system }}-vm

_setup-extra-files system: _unlock-bw
    # Getting SSH host key from bitwarden to decrypt secrets on host
    @install -d -m755 "{{ extra_files_dir }}/persist/etc/ssh"
    @bw get \
        --session $(cat {{ bw_session_file }}) \
        notes {{ system }}-host-key \
        > {{ extra_files_dir }}/persist/etc/ssh/ssh_host_ed25519_key
    @chmod 600 {{ extra_files_dir }}/persist/etc/ssh/ssh_host_ed25519_key

_cleanup-extra-files:
    # Cleaning up tmp dir
    @rm -r {{ extra_files_dir }}

_unlock-bw:
    # Sync bitwarden
    @bw sync
    # Unlocking bitwarden
    @if [ ! -f {{ bw_session_file }} ]; then bw unlock --raw > {{ bw_session_file }}; fi

_cleanup-vm-image system:
  # Removing old disk image
  @rm -f "{{ system }}.qcow2"
