{
  flake.modules.nixos.security-kernel =
    {
      lib,
      config,
      ...
    }:
    let
      inherit (lib.modules) mkIf mkAfter;
      inherit (lib.lists) optionals concatLists;
    in
    {
      config = {
        security = {
          protectKernelImage = true;
          lockKernelModules = false; # breaks virtd, wireguard and iptables

          forcePageTableIsolation = true;

          # User namespaces are required for sandboxing
          allowUserNamespaces = true;

          allowSimultaneousMultithreading = true;
        };

        boot = {
          kernel.sysctl = {
            # The Magic SysRq key is a key combo that allows users connected to the
            # system console of a Linux kernel to perform some low-level commands.
            # Disable it, since we don't need it, and is a potential security concern.
            "kernel.sysrq" = 0;

            # Restrict ptrace() usage to processes with a pre-defined relationship
            # (e.g., parent/child)
            "kernel.yama.ptrace_scope" = 3;

            # Hide kptrs even for processes with CAP_SYSLOG
            "kernel.kptr_restrict" = 2;

            # Disable bpf() JIT (to eliminate spray attacks)
            "net.core.bpf_jit_enable" = false;

            # Avoid kernel memory address exposures via dmesg
            "kernel.dmesg_restrict" = 1;

            # Prevent unintentional fifo writes
            "fs.protected_fifos" = 2;

            # Prevent unintended writes to already-created files
            "fs.protected_regular" = 2;

            # Disable SUID binary dump
            "fs.suid_dumpable" = 0;

            # Prevent unprivileged users from creating hard or symbolic links to files
            "fs.protected_symlinks" = 1;
            "fs.protected_hardlinks" = 1;

            # Disallow profiling at all levels without CAP_SYS_ADMIN
            "kernel.perf_event_paranoid" = 3;

            # Require CAP_BPF to use bpf
            "kernel.unprivileged_bpf_disabled" = true;

            # Prevent boot console log leaking information
            "kernel.printk" = "3 3 3 3";

            # Restrict loading TTY line disciplines to the CAP_SYS_MODULE capability
            "dev.tty.ldisc_autoload" = 0;

            # Disable kexec
            "kernel.kexec_load_disabled" = true;

            # Disable TIOCSTI ioctl
            "dev.tty.legacy_tiocsti" = 0;

            # "kernel.modules_disabled" = 1; # FIXME: breaks boot
            # "net.core.bpf_jit_harden" = 2; # Performance impact
          };

          # Kernel parameters for hardening (broadly applicable only —
          # fixed CPU-topology tuning such as nohz_full does not belong in a
          # generic module).
          kernelParams = [
            # make stack-based attacks on the kernel harder
            "randomize_kstack_offset=on"

            # controls the behavior of vsyscalls
            "vsyscall=none"

            # reduce most of the exposure of a heap attack to a single cache
            "slab_nomerge"

            # Disable debugfs which exposes sensitive kernel data
            "debugfs=off"

            # Convert kernel oops to panic
            "oops=panic"

            # only allow signed modules
            "module.sig_enforce=1"

            # blocks unsigned code and kernel modification
            "lockdown=integrity"

            # enable buddy allocator free poisoning
            "page_poison=on"

            # performance improvement for direct-mapped memory-side-cache
            "page_alloc.shuffle=1"

            # for debugging kernel-level slab issues
            "slub_debug=FZP"

            # disable sysrq keys
            "sysrq_always_enabled=0"

            # ignore access time updates on files
            "rootflags=noatime"

            # prevent the kernel from blanking plymouth out of the fb
            "fbcon=nodefer"
          ];

          blacklistedKernelModules = concatLists [
            # Obscure network protocols
            [
              "dccp"
              "sctp"
              "rds"
              "tipc"
              "n-hdlc"
              "netrom"
              "x25"
              "ax25"
              "rose"
              "decnet"
              "econet"
              "af_802154"
              "ipx"
              "appletalk"
              "psnap"
              "p8022"
              "p8023"
              "can"
              "atm"
            ]

            # Old or rare or insufficiently audited filesystems
            [
              "adfs"
              "affs"
              "befs"
              "bfs"
              "cramfs"
              "cifs"
              "efs"
              "erofs"
              "exofs"
              "freevxfs"
              "f2fs"
              "vivid" # Virtual Video Test Driver (unnecessary)
              "gfs2"
              "hpfs"
              "hfs"
              "hfsplus"
              "jffs2"
              "jfs"
              "ksmbd"
              "minix"
              "nfsv3"
              "nfsv4"
              "nfs"
              "nilfs2"
              "omfs"
              "qnx4"
              "qnx6"
              "squashfs" # compressed read-only file system (used by live CDs)
              "sysv"
              "udf"
            ]

            # Disable pc speakers, does anyone actually use these
            [
              "pcspkr"
              "snd_pcsp"
            ]

            # Disable Thunderbolt and FireWire to prevent DMA attacks
            [
              "thunderbolt"
              "firewire-core"
            ]

            (optionals (!config.hardware.bluetooth.enable or false) [
              "bluetooth"
              "btusb"
            ])
          ];
        };

        # module.sig_enforce and lockdown reject every module whose certificate
        # is not embedded in the kernel image; the stock image embeds none.
        system.systemBuilderCommands =
          let
            kernelPackages = config.boot.kernelPackages;
            target = kernelPackages.kernel.target;
            image = kernelPackages.rebuildImage {
              inherit target;
              inherit (config.system) modulesTree;
            };
          in
          mkIf (kernelPackages ? rebuildImage) (mkAfter ''
            ln -sf -- ${image}/${target} $out/kernel
          '');
      };
    };
}
