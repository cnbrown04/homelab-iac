# The VMs on the pantheon cluster. To add a VM, add one entry to this map, with
# the node that runs it. Do not write a new resource block. See AGENTS.md,
# section 4, "Repository layout".
locals {
  # The settings that each VM of the typhon cluster shares. The VMs are on
  # VLAN 20, 10.0.20.0/24. See typhon-cluster/.
  typhon = {
    description       = "Talos, the typhon cluster. OpenTofu manages this VM from homelab-iac."
    protection        = true
    bios              = "ovmf"
    machine           = "q35"
    cpu_type          = "host"
    tablet_device     = false
    agent_wait_for_ip = false
    efi_disk          = { datastore_id = "local-lvm" }
    network_devices   = [{ bridge = "vmbr0", vlan_id = 20 }]
  }

  typhon_network = {
    datastore_id = "local-lvm"
    ipv4_gateway = "10.0.20.1"
    dns_servers  = ["10.0.20.1"]
  }

  vms = {
    typhon-cp-1 = merge(local.typhon, {
      node_name      = "gaia"
      vm_id          = 501
      tags           = ["typhon", "talos", "controlplane"]
      cpu_cores      = 6
      memory_mb      = 6144
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 32, import_from = proxmox_download_file.talos["gaia"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.11/24" })
    })
    typhon-w-1 = merge(local.typhon, {
      node_name      = "gaia"
      vm_id          = 511
      tags           = ["typhon", "talos", "worker"]
      cpu_cores      = 8
      memory_mb      = 8192
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 64, import_from = proxmox_download_file.talos["gaia"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.21/24" })
    })
    typhon-w-2 = merge(local.typhon, {
      node_name      = "gaia"
      vm_id          = 512
      tags           = ["typhon", "talos", "worker"]
      cpu_cores      = 8
      memory_mb      = 8192
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 64, import_from = proxmox_download_file.talos["gaia"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.22/24" })
    })
    # A VF of the iGPU of hyperion, for the transcodes of Jellyfin. Ansible
    # creates the VF and the mapping. See the role proxmox_gpu_passthrough. A
    # VF has no option ROM, so rombar is off.
    typhon-w-3 = merge(local.typhon, {
      node_name      = "hyperion"
      vm_id          = 513
      tags           = ["typhon", "talos", "worker"]
      cpu_cores      = 8
      memory_mb      = 6144
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 64, import_from = proxmox_download_file.talos["hyperion"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.23/24" })
      pci_mappings   = [{ mapping = "hyperion-igpu", rombar = false }]
    })
    typhon-w-4 = merge(local.typhon, {
      node_name      = "hyperion"
      vm_id          = 514
      tags           = ["typhon", "talos", "worker"]
      cpu_cores      = 8
      memory_mb      = 6144
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 64, import_from = proxmox_download_file.talos["hyperion"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.24/24" })
    })
    # The jobs of Gitea Actions. No other app runs on it. See
    # typhon-cluster/apps/gitea-runner/.
    typhon-w-5 = merge(local.typhon, {
      node_name      = "gaia"
      vm_id          = 515
      tags           = ["typhon", "talos", "worker"]
      cpu_cores      = 8
      memory_mb      = 8192
      disks          = [{ interface = "scsi0", datastore_id = "local-lvm", size = 128, import_from = proxmox_download_file.talos["gaia"].id }]
      initialization = merge(local.typhon_network, { ipv4_address = "10.0.20.25/24" })
    })

    # The file server. Samba and OpenCloud share /lethe/shares of gaia through
    # virtiofs, so it must run on gaia. Ansible creates the directory mapping
    # and configures the VM. See ansible/playbooks/mnemosyne.yml.
    mnemosyne = {
      node_name   = "gaia"
      vm_id       = 200
      description = "Samba and OpenCloud, the shares in /lethe/shares. OpenTofu manages this VM from homelab-iac."
      protection  = true
      tags        = ["samba", "opencloud", "debian"]
      cpu_type    = "host"
      cpu_cores   = 2
      memory_mb   = 8192
      # The image has no guest agent. Ansible installs it.
      agent_wait_for_ip = false
      disks             = [{ interface = "scsi0", datastore_id = "local-lvm", size = 32, import_from = proxmox_download_file.debian["gaia"].id }]
      network_devices   = [{ bridge = "vmbr0" }]
      initialization = {
        datastore_id = "local-lvm"
        ipv4_address = "10.0.1.16/24"
        ipv4_gateway = "10.0.1.1"
        dns_servers  = ["10.0.1.1"]
        user_account = {
          username = "iac-admin"
          keys     = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP88BOfNMfJoF99u1UYpf3CDUGl5nv+Ovbh0B8fyaqTH"]
        }
      }
      # expose_acl passes the POSIX ACLs and the extended attributes, for the
      # macOS metadata of Samba (streams_xattr).
      virtiofs_mappings = [{ mapping = "lethe-shares", expose_acl = true }]
    }

    # The SIEM: the Wazuh manager, indexer, and dashboard on one VM. Wazuh
    # asks for 4 vCPU and 8 GiB for 1 to 25 agents. Ansible installs it. See
    # ansible/playbooks/argus.yml.
    argus = {
      node_name   = "tartarus"
      vm_id       = 400
      description = "Wazuh, the SIEM, Ubuntu 24.04. OpenTofu manages this VM from homelab-iac."
      protection  = true
      tags        = ["siem", "ubuntu"]
      cpu_type    = "host"
      cpu_cores   = 4
      memory_mb   = 8192
      # The image has no guest agent. Ansible installs it.
      agent_wait_for_ip = false
      disks             = [{ interface = "scsi0", datastore_id = "local-lvm", size = 100, import_from = proxmox_download_file.ubuntu["tartarus"].id }]
      network_devices   = [{ bridge = "vmbr0" }]
      initialization = {
        datastore_id = "local-lvm"
        ipv4_address = "10.0.1.18/24"
        ipv4_gateway = "10.0.1.1"
        dns_servers  = ["10.0.1.1"]
        user_account = {
          username = "iac-admin"
          keys     = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP88BOfNMfJoF99u1UYpf3CDUGl5nv+Ovbh0B8fyaqTH"]
        }
      }
    }

    # The agents of Multica: Claude Code, Codex, and OpenCode. The agents run
    # commands of their own choice, so they have their own VM. Ansible
    # configures it. See ansible/playbooks/daedalus.yml.
    daedalus = {
      node_name   = "hyperion"
      vm_id       = 300
      description = "The agents of Multica, Ubuntu 24.04. OpenTofu manages this VM from homelab-iac."
      tags        = ["agents", "ubuntu"]
      cpu_type    = "host"
      cpu_cores   = 4
      memory_mb   = 4096
      # The image has no guest agent. Ansible installs it.
      agent_wait_for_ip = false
      disks             = [{ interface = "scsi0", datastore_id = "local-lvm", size = 64, import_from = proxmox_download_file.ubuntu["hyperion"].id }]
      network_devices   = [{ bridge = "vmbr0" }]
      initialization = {
        datastore_id = "local-lvm"
        ipv4_address = "10.0.1.19/24"
        ipv4_gateway = "10.0.1.1"
        dns_servers  = ["10.0.1.1"]
        user_account = {
          username = "iac-admin"
          keys     = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP88BOfNMfJoF99u1UYpf3CDUGl5nv+Ovbh0B8fyaqTH"]
        }
      }
    }

    # The game servers of Calagopus. Wings runs each server in Docker, and the
    # panel in typhon controls Wings. Ansible configures it. See
    # ansible/playbooks/dionysus.yml.
    dionysus = {
      node_name   = "theia"
      vm_id       = 600
      description = "The game servers of Calagopus, Ubuntu 24.04. OpenTofu manages this VM from homelab-iac."
      protection  = true
      tags        = ["games", "ubuntu"]
      cpu_type    = "host"
      cpu_cores   = 12
      memory_mb   = 12288
      # The image has no guest agent. Ansible installs it.
      agent_wait_for_ip = false
      disks             = [{ interface = "scsi0", datastore_id = "local-lvm", size = 200, import_from = proxmox_download_file.ubuntu["theia"].id }]
      network_devices   = [{ bridge = "vmbr0" }]
      initialization = {
        datastore_id = "local-lvm"
        ipv4_address = "10.0.1.20/24"
        ipv4_gateway = "10.0.1.1"
        dns_servers  = ["10.0.1.1"]
        user_account = {
          username = "iac-admin"
          keys     = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP88BOfNMfJoF99u1UYpf3CDUGl5nv+Ovbh0B8fyaqTH"]
        }
      }
    }
  }
}

module "vm" {
  source   = "../../modules/vm"
  for_each = local.vms

  node_name         = each.value.node_name
  vm_id             = each.value.vm_id
  name              = try(each.value.name, each.key)
  description       = try(each.value.description, "")
  protection        = try(each.value.protection, false)
  tags              = try(each.value.tags, [])
  bios              = try(each.value.bios, "seabios")
  machine           = try(each.value.machine, "q35")
  cpu_type          = try(each.value.cpu_type, "x86-64-v2-AES")
  cpu_cores         = try(each.value.cpu_cores, 2)
  memory_mb         = try(each.value.memory_mb, 2048)
  tablet_device     = try(each.value.tablet_device, true)
  agent_wait_for_ip = try(each.value.agent_wait_for_ip, true)
  efi_disk          = try(each.value.efi_disk, null)
  disks             = each.value.disks
  network_devices   = each.value.network_devices
  initialization    = try(each.value.initialization, null)
  pci_mappings      = try(each.value.pci_mappings, [])
  virtiofs_mappings = try(each.value.virtiofs_mappings, [])
  usb_devices       = try(each.value.usb_devices, [])
  serial_devices    = try(each.value.serial_devices, [])
}
