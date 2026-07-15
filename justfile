# List options
default:
    @just --list

flake := justfile_directory() + "?submodules=1"

# Check flake
check:
    nix flake check {{ flake }}

# Deploy configuration for 'system'
deploy system:
  deploy {{ flake }}#{{ system }}

# Build and run vm to test configuration for 'system'
vm system:
  # Building {{ system }} vmWithDisko
  nom build {{ flake }}#nixosConfigurations.{{ system }}.config.system.build.vmWithDisko

  # Running vm
  @./result/bin/disko-vm

test-iso:
  nom build {{ flake }}#nixosConfigurations.install-iso.config.system.build.isoImage

  qemu-system-x86_64 -m 256 -cdrom result/iso/*.iso -enable-kvm

extra_files_dir := `mktemp -d`
bw_session_file := justfile_directory() / ".bw-session"

# Set up new host with nixos-anywhere using nixosConfiguration 'system'
setup system host: (_setup-extra-files system) && _cleanup-extra-files
    # Running nixos-anywhere
    nixos-anywhere \
        --extra-files {{ extra_files_dir }} \
        --flake {{ flake }}#{{ system }} \
        {{ host }}

_setup-extra-files system: _unlock-bw
    # Setting up extra files in `{{ extra_files_dir }}`
    @install -d -m755 "{{ extra_files_dir }}/persist/etc/ssh"

    # Getting `{{ system }}-host-key` from bitwarden to decrypt secrets on host
    @bw get \
        --session $(cat {{ bw_session_file }}) \
        notes {{ system }}-host-key \
        > {{ extra_files_dir }}/persist/etc/ssh/ssh_host_ed25519_key

    @chmod 600 {{ extra_files_dir }}/persist/etc/ssh/ssh_host_ed25519_key

_cleanup-extra-files:
    # Cleaning up tmp dir
    @rm -r {{ extra_files_dir }}

_unlock-bw:
    # Bitwarden login
    @bw login --check || bw login

    # Unlocking bitwarden
    @BW_SESSION=$(cat {{ bw_session_file }}) bw unlock --check \
      || (bw unlock --raw > {{ bw_session_file }} \
          && BW_SESSION=$(cat {{ bw_session_file }}) bw unlock --check)

    # Sync bitwarden
    @bw sync
