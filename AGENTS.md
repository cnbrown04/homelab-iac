# Agent rules for this repository

These rules apply to every agent and every person who writes content here.

## 1. Write in Simplified Technical English

Write all chat replies, code comments, documents, and commit messages in
ASD-STE100 Simplified Technical English. See https://www.asd-ste100.org/.

The standard has two parts: a dictionary of approved words, and 53 writing
rules. Use the rules below. They are the part of the standard that changes
the text most.

### Words

- Use one word for one meaning. Do not use a synonym later in the same
  document. If you write "delete", do not change to "remove".
- Use one part of speech for one word. "Test" is a noun or a verb, but keep
  to one use in one document.
- Use the approved word when a simple word exists: "start" and not
  "initiate", "use" and not "utilize", "before" and not "prior to".
- Keep technical names and technical verbs. "OpenTofu", "SOPS", "encrypt",
  and "provision" are correct.
- Do not use more than three nouns together. Write "the token for the API of
  Proxmox" and not "the Proxmox API token cluster".

### Sentences

- Write one instruction in one sentence.
- Keep an instruction to 20 words or less. Keep a description to 25 words
  or less.
- Use the active voice. Write "OpenTofu creates the VM" and not "the VM is
  created by OpenTofu".
- Use the imperative for an instruction. Write "Run `mise install`."
- Use the simple present or the simple past tense. Do not use the future
  tense and do not use the perfect tense.
- Do not use a verb that ends in "-ing" as the main verb.
- Keep the articles "a", "an", and "the". Do not delete them to make the
  text short.
- Write a paragraph of six sentences or less.

### Warnings and cautions

Put the warning before the instruction. Give the condition first, then the
action.

### Exceptions

These rules do not apply to:

- Command names, file paths, flags, and code.
- Output that you copy from a tool.
- Text that you quote from a third party.

## 2. Use Conventional Commits

Write every commit message in the Conventional Commits format. See
https://www.conventionalcommits.org/.

```
<type>(<scope>): <description>
```

### Types

| Type | Use |
| --- | --- |
| `feat` | A new capability. |
| `fix` | A correction of a defect. |
| `docs` | A change to documents only. |
| `refactor` | A change that does not add a capability or correct a defect. |
| `test` | A change to tests only. |
| `ci` | A change to the GitHub Actions workflows. |
| `build` | A change to the toolchain, for example `mise.toml`. |
| `chore` | Other work, for example a version bump. |

### Scopes

Use the area of the repository as the scope: `tofu`, `ansible`, `mise`,
`ci`, `docs`, `secrets`. Use no scope if the change touches many areas.

### Rules

- Write the description in the imperative. Write "add the node" and not
  "added the node" or "adds the node".
- Start the description with a lower case letter. Do not put a full stop at
  the end.
- Keep the first line to 72 characters or less.
- Write the first line only. A commit message has no body. Put the reason for
  the change in the pull request.
- Mark a breaking change with a `!` after the type. A footer is the one
  exception to the rule above.

### Branches

Name a branch `<type>/<short-description>`, for example
`feat/proxmox-vm-module`. Use the same type names as the commits.

## 3. Ask before you write to git

Do not run `git commit`, `git push`, or `gh pr create` unless the owner gives
permission for that action.

- Make the change to the file, then stop. Tell the owner what is ready.
- Do not ask for permission to commit. The owner commits, or tells you to
  commit.
- At the end of a change that is complete, give a commit message in the
  Conventional Commits format. The owner uses it to commit.
- Permission for one commit is not permission for the next commit.
- This rule covers a new branch on the remote, a push, and a pull request.
- `git add`, `git status`, and `git diff` need no permission.

## 4. Project context

This repository manages a homelab. OpenTofu manages the Proxmox guests.
Ansible manages the hosts. The pipelines apply each change after the owner
approves it. The owner pushes to `main` directly for now.

### The hosts

Always refer to a machine by its hostname, not by its provider.

| Host | Role | LAN | Tailnet |
| --- | --- | --- | --- |
| `atlas` | Proxmox VE, standalone. Runs Home Assistant (VMID `100`). | `10.0.1.124` | `100.64.0.3` |
| `gaia` | Proxmox VE, cluster `pantheon` | `10.0.1.120` | `100.64.0.5` |
| `hyperion` | Proxmox VE, cluster `pantheon` | `10.0.1.101` | `100.64.0.2` |
| `tartarus` | Proxmox VE, cluster `pantheon` | `10.0.1.113` | `100.64.0.4` |
| `theia` | Proxmox VE, cluster `pantheon` | `10.0.1.131` | `100.64.0.1` |
| `hermes` | Public VPS, Ubuntu 24.04. The owner has a noVNC console in vPanel. | `192.255.220.7` (public) | `tag:hermes`, Wazuh only |
| `mnemosyne` | File server VM on `gaia` (VMID `200`), Debian 13. Runs Samba and OpenCloud. | `10.0.1.16` | MagicDNS |
| `argus` | SIEM VM on `tartarus` (VMID `400`), Ubuntu 24.04. Runs Wazuh. | `10.0.1.18` | MagicDNS |
| `daedalus` | VM of the coding agents on `hyperion` (VMID `300`), Ubuntu 24.04. Runs the daemon of Multica. | `10.0.1.19` | MagicDNS |
| `dionysus` | VM of the game servers on `theia` (VMID `600`), Ubuntu 24.04. Runs Wings of Calagopus and mc-router. | `10.0.1.20` | MagicDNS |

`theia` and `hyperion` have Intel AMT (Standard Manageability, no KVM), for
power control only. The web UI is at `https://10.0.1.221:16993` (`theia`) and
`https://10.0.1.222:16993` (`hyperion`), with the user `admin`. AMT uses TLS
only, and the tailnet does not reach it.

`gaia` has an iDRAC at `https://10.0.1.121`, with a virtual console. Use it when
the network of `gaia` is down. The network card of `gaia` is a Dell NWMNX, since
29 December 2026. `vmbr0` uses its RJ45 port `eno3`, at 1 Gbit/s.

Proxmox VE is 9.3 on Debian trixie. The `pantheon` cluster runs the Talos
Kubernetes cluster `typhon`.
The web UI of each node is at `https://<host>.vnet.buildwithcaleb.com`, with a
Let's Encrypt certificate and the Pocket ID login (realm `pocketid`).
Ansible logs in to each host as `iac-admin`, with the key in
`ansible/iac-admin-key.pub` and sudo with no password. The 1Password agent
signs each login, and asks the owner to approve the first use.

### The `typhon` cluster

Talos v1.14 and Kubernetes 1.37, on VLAN 20 (`10.0.20.0/24`). The API is at
the VIP `https://10.0.20.10:6443`. OpenTofu makes the VMs. talhelper makes the
Talos config. Flux deploys the rest from `main`, with a read-only deploy key.
A SOPS file in `typhon-cluster/` has two keys: the owner key and the key of
the cluster.

| VM | VMID | Node | IP |
| --- | --- | --- | --- |
| `typhon-cp-1` | `501` | `gaia` | `10.0.20.11` |
| `typhon-w-1` | `511` | `gaia` | `10.0.20.21` |
| `typhon-w-2` | `512` | `gaia` | `10.0.20.22` |
| `typhon-w-3` | `513` | `hyperion` | `10.0.20.23`, with a VF of the iGPU of `hyperion` |
| `typhon-w-4` | `514` | `hyperion` | `10.0.20.24` |
| `typhon-w-5` | `515` | `gaia` | `10.0.20.25`, for the Gitea jobs only |

- The cluster has one control plane. `gaia` holds the NFS storage, so `gaia`
  is a single point of failure already.
- `gaia` has `10.0.20.5` on VLAN 20. It exports `/lethe/k8s`, `/lethe/data`,
  and `/lethe/data/media`, and `/lethe/shares` read-only, to the Talos nodes
  only, but not to `typhon-w-5`. It routes VLAN 20 for the tailnet.
- `tartarus` has `10.0.20.6` on VLAN 20. It exports `/styx` to the Talos
  nodes only. Only File Browser mounts it.
- The Cilium LoadBalancer pool is `10.0.20.200` to `10.0.20.249`. The UniFi
  DHCP range is `10.0.20.100` to `10.0.20.199`.
- A Talos worker has 8 GiB of RAM or less. The data of an app goes to NFS,
  and SQLite goes to `local-path`.
- The files of a cluster go in `<name>-cluster/`.
- The Pangolin site `typhon` (identifier `typhon-cluster`) is a basic
  WireGuard site, not Newt. Newt runs
  WireGuard in userspace, and it gave about 40 Mbit/s. Gerbil and the pod
  `pangolin-wireguard` both use kernel WireGuard. The pod has the tunnel
  address `100.89.128.4`, and it sends TCP port 80 to the Gateway
  `10.0.20.200`. Gerbil does not answer a ping through the tunnel.
- Audiobookshelf is at `audiobooks.buildwithcaleb.com`, with no Pangolin
  login. It logs in with its own users and with OIDC through Pocket ID. The
  owner made its Pocket ID client by hand.
  - The books are in `/lethe/data/media/audiobooks`, mounted at `/audiobooks`.
    The metadata and the daily backups (01:30) are in
    `/lethe/k8s/audiobookshelf-metadata`. The SQLite database is on
    `local-path`.
  - The pod runs as user 1000 with the extra group 65534, so it can write
    the old covers and `metadata.json` files of `nobody`.
  - To restore the database: put a database at
    `/lethe/k8s/audiobookshelf-metadata/migrate/absdatabase.sqlite`, then
    delete the pod and the claim `config`. The init container copies it.
- Jellyfin is at `jellyfin.buildwithcaleb.com`, with no Pangolin login. It
  runs on `typhon-w-3` only, for the iGPU of `hyperion`.
  - The iGPU uses SR-IOV. The host keeps the PF with `xe`, so the HDMI port
    of `hyperion` shows the host console. `typhon-w-3` gets the VF
    `0000:00:02.1`. Jellyfin asks for `gpu.intel.com/xe`.
  - A udev rule makes the VF when `xe` binds the PF. After a reboot of
    `hyperion`, run the role `proxmox_gpu_passthrough` if the IOMMU group of
    the VF changes. The mapping must match it, or the VM does not start.
  - The libraries are in `/lethe/data/media`, mounted at `/media`. The
    transcodes go to the dataset `lethe/data/media/transcode`, which user
    1000 owns. The metadata is in `/lethe/k8s/jellyfin/metadata`. The SQLite
    database and the settings are on `local-path`.
  - To restore the config: put the folders `config`, `data`, `plugins`, and
    `root` in `/lethe/k8s/jellyfin/migrate/`, then delete the pod and the
    claim `config`. The init container copies them.
- Silo is at `silo.buildwithcaleb.com`, with no Pangolin login. It is a second
  media server, next to Jellyfin. On the LAN, it is at
  `http://10.0.20.202:8080`.
  - It runs on `typhon-w-3` and shares the iGPU with Jellyfin. The Intel GPU
    plugin gives the iGPU to two pods (`-shared-dev-num=2`).
  - The first visitor of a new Silo makes the admin account, and Silo has no
    setup code. So delete its Pangolin resource before you empty its database.
  - It reads `/lethe/data/media` at `/media`, read-only. The transcodes are in
    `/lethe/data/silo-transcode`. Do not put them in the transcode folder of
    Jellyfin, because Jellyfin deletes old files there.
  - It has its own Postgres pod with pgvector, and a Redis pod. The database
    and the plugins are on `local-path`. The artwork is in
    `/lethe/k8s/silo/store`.
  - Silo makes its own daily backup (02:00 UTC) in
    `/lethe/k8s/silo/store/backups`, so it has no CronJob. The command
    `silo backup restore` restores it. A restore needs the same `SECRET_KEY`,
    from `silo.sops.yaml`.
  - The container starts the program `silo`, not the entrypoint of the image,
    which needs root.
  - Silo has no release yet, so the image has a tag `build-<number>`. A build
    can change the database, and Silo cannot go back to an older build. Read
    the changes before you merge its pull request.
- Sonarr, Radarr, Prowlarr, Chaptarr, and qBittorrent are at
  `<app>.buildwithcaleb.com`, with the Pangolin login. Chaptarr manages the
  audiobooks in `/media/audiobooks`.
  - Sonarr, Radarr, Prowlarr, and Chaptarr have no login of their own
    (`<APP>__AUTH__METHOD=External`). The Pangolin login is the only login, so
    their Pangolin resources must keep SSO on. The API still needs the API
    key. qBittorrent and Jackett keep their own login.
  - Each mounts `/lethe/data/media` at `/media` (Prowlarr does not), so an
    import is a hard link.
    The root folders are `/media/tv`, `/media/anime`, and `/media/movies`.
    qBittorrent saves to `/media/downloads`.
  - Each service keeps the port of the app (`8989`, `7878`, `9696`, `8789`,
    `8080`), because the old settings of the apps use
    `http://<app>.<app>.svc.cluster.local:<port>`.
  - The SQLite databases are on `local-path`. The backups of the app are in
    `/lethe/k8s/<app>/Backups`. To restore the config: put the old config
    folder in `/lethe/k8s/<app>/migrate/`, then delete the pod and the claim
    `config`.
- qBittorrent sends each torrent through ProtonVPN, with gluetun as a sidecar
  in its pod. The firewall of gluetun drops each packet outside the tunnel,
  and qBittorrent binds to `tun0` only while the forwarded port is up. The pod
  uses the DNS of gluetun. Do not add `FIREWALL_OUTBOUND_SUBNETS`.
  `typhon-cluster/apps/qbittorrent/gluetun.sops.yaml` holds the WireGuard key.
- Jackett is at `jackett.buildwithcaleb.com`, with the Pangolin login.
  Chaptarr uses it. Its config is JSON, not SQLite, so it is on NFS in
  `/lethe/k8s/jackett/Jackett`.
- File Browser (FileBrowser Quantum) is at `filebrowser.buildwithcaleb.com`,
  with the Pangolin login. It has no login of its own (`noauth`), so its
  Pangolin resource must keep SSO on. It runs as user 1000, with the extra
  group 3000. Its SQLite database is on `local-path`.
  - It mounts `/lethe/data` at `/data` and `/styx` at `/styx`. It mounts
    `/lethe/shares` at `/shares` and `/lethe/k8s` at `/k8s`, read-only. The
    owner chose this on 14 December 2026.
  - The media is in `/data/media`. The source `k8s` hides
    `/k8s/etcd-backups`.
  - A move keeps a hard link, but a copy makes a new file. After a change,
    run Refresh & Scan in Sonarr, Radarr, or Chaptarr.
- Seerr is at `seerr.buildwithcaleb.com`, with no Pangolin login. Its users
  log in with their Jellyfin accounts. It reaches Jellyfin, Sonarr, and Radarr
  by their service names. Its SQLite database and `settings.json` are on
  `local-path`. To restore: put the old config folder in
  `/lethe/k8s/seerr/migrate/`, then delete the pod and the claim `config`.
- Karakeep and Sure are at `<app>.buildwithcaleb.com`, with no Pangolin
  login. Karakeep is the bookmark manager. Karakeep and Sure stay.
  - Each app logs in with Pocket ID, with the client ID `<app>`. The login
    button uses the name of the SSO, `Cerberus`. Only `homelab_admin` can use
    the clients. The owner made them by hand. The password login stays for
    when Pocket ID is down, and no app makes a new account.
  - Karakeep has a public client with PKCE. The first Pocket ID login links
    the account with the same email. `DISABLE_SIGNUPS` is on.
  - The first Pocket ID login of Sure asks for the Sure password one time
    (`AUTH_JIT_MODE=link_only`). Sure makes its encryption keys from
    `SECRET_KEY_BASE`. Do not set `ACTIVE_RECORD_ENCRYPTION_*`, because Sure
    then cannot read its data.
  - Karakeep and Sure keep their live data in the cluster, on `local-path`.
    Sure has a Postgres pod, not PlanetScale. A daily CronJob backs up each
    app to `/lethe/k8s/<app>/Backups` on `gaia`. Daily CronJobs also back up
    `jellyfin`, `seerr`, `qbittorrent`, `shelfmark`, and `filebrowser` to
    `/lethe/k8s/<app>/Backups`.
  - The StorageClass `local-path` uses `reclaimPolicy: Retain`.
  - On `gaia`, `sanoid` takes local ZFS snapshots of `lethe/shares`,
    `lethe/k8s`, and `lethe/data/media`. The role `talos_etcd_backup` takes a
    daily etcd snapshot of `typhon-cp-1` into `/lethe/k8s/etcd-backups`, with
    a Talos client certificate restricted to `os:etcd:backup`.
  - The group `homelab_backup` (`atlas`, `gaia`, `mnemosyne`, `argus`) sends
    daily restic backups to the dedicated R2 bucket `homelab-backup`. `hermes`
    uses its own bucket `homelab-hermes-backup`.
  - Each pod runs as a user that is not root, so each namespace is
    `restricted`. Karakeep starts its own processes, not the entrypoint of
    the image.
  - Karakeep runs the migration, the web app, and the workers in one pod, with
    Meilisearch and Chrome in their own pods.
- Multica is at `multica.buildwithcaleb.com`, with no Pangolin login. It gives
  tasks to coding agents. The owner chose it on 25 December 2026.
  - The agents do not run in `typhon`. The daemon on the VM `daedalus` runs
    them, and connects to Multica as a browser does.
  - Multica has no OIDC login. Our two images have a patch
    (`scripts/multica.patch`) that sends the Google login to Pocket ID. So the
    variables have the names `GOOGLE_*`. The Pocket ID client is `multica`, with
    PKCE off. The callback URL is
    `https://multica.buildwithcaleb.com/auth/callback`.
  - `ALLOWED_EMAILS` in `multica.sops.yaml` holds the only email that can log
    in. When Pocket ID is down, ask for a login code by email. No email goes out,
    but the backend writes the code to its log
    (`kubectl -n multica logs deploy/backend`).
  - To upgrade: run `scripts/multica-image.sh <version> --push`, then
    `gh workflow run images.yml`. Then change `multica_agent_version` and
    `multica_agent_checksum` in the role `multica_agent`, and run the playbook
    of `daedalus`. Renovate does not bump Multica.
  - The iOS app has no build in the App Store. After an upgrade, run
    `gh workflow run multica-ios.yml`. It builds the version of `backend.yaml` on
    a macOS runner of GitHub, and puts the IPA and the SideStore source in the
    release `multica-ios`. SideStore signs the app on the phone. The app logs in
    with a code from the log only, not with Pocket ID.
  - The Gateway sends `/ws` and `/api/daemon/ws` to the backend, because the web
    app cannot forward a WebSocket.
  - Postgres (with pgvector) and the uploads are on `local-path`. A daily
    CronJob copies them to `/lethe/k8s/multica/Backups`.
- Calagopus is at `games.buildwithcaleb.com`, with no Pangolin login. It is
  the panel for the game servers. The owner chose it on 26 December 2026.
  - The game servers do not run in `typhon`. Wings on the VM `dionysus` runs
    them. The panel calls Wings at `http://10.0.1.20:8080`. Wings calls the panel
    at its public name.
  - The browser of a user reaches Wings through the panel
    (`APP_ENABLE_WINGS_PROXY`), so Wings has no public name. The node needs the
    public URL `https://games.buildwithcaleb.com/wings-proxy/<UUID of the node>`.
    Without it, the browser calls the LAN address, and the console does not load.
  - The panel and Wings must have the same version. Change the image in
    `panel.yaml` with `calagopus_wings_version` and `calagopus_wings_checksum` in
    the role `calagopus_wings`. Then run the playbook of `dionysus`. Do not
    upgrade Wings from the panel.
  - The database holds the settings, the nodes, and the OAuth provider, not this
    repository. The Pocket ID client is `calagopus`.
  - The first visitor of an empty panel makes the admin account, and a new panel
    lets each visitor register. So delete its Pangolin resource before you empty
    its database.
  - The OAuth provider makes an account for each user of Pocket ID, also when
    registration is off. The option "Only allow Login" stops this.
  - If the password is lost, run `kubectl -n calagopus exec -it deploy/panel --
    panel-rs users reset-password`.
  - Postgres and the assets are on `local-path`. A daily CronJob copies them to
    `/lethe/k8s/calagopus/Backups`. A restore needs the same
    `APP_ENCRYPTION_KEY`, from `calagopus.sops.yaml`.
- Gitea is at `git.buildwithcaleb.com`, with no Pangolin login. It holds
  private repositories and pull mirrors of GitHub. GitHub stays the source of
  `homelab-iac`. The owner chose this on 22 December 2026.
  - A visitor with no login sees each public repository, and nothing of a
    private one (`REQUIRE_SIGNIN_VIEW=false`). A new repository is private. The
    owner chose this on 24 December 2026.
  - It logs in with Pocket ID (client `gitea`, with a secret). The init
    container `login-source` writes the login source `Cerberus` to the
    database at each start. Only `homelab_admin` can log in, and gets the
    admin role. The first login makes the account.
  - The `GITEA__` variables in `gitea.yaml` hold the settings. A change in
    the admin page does not change them.
  - SSH is public on `git.buildwithcaleb.com:2222`. The path is Gerbil, the
    Traefik entry point `tcp-2222`, the Pangolin resource `gitea-ssh`, the pod
    `pangolin-wireguard`, and the Service `gitea-ssh` (`10.96.0.22`). Gitea
    accepts keys only. It does not see the IP of the client.
  - The repositories, the LFS files, and the packages are in
    `/lethe/k8s/gitea`. The SQLite database and the SSH host keys are on
    `local-path`. A daily CronJob copies them to `/lethe/k8s/gitea/Backups`.
  - The init container `themes` runs `themes.sh`. It downloads the GitHub
    and Revika themes at fixed versions to the volume `data`. Renovate does not
    bump them. Upgrade them after a major Gitea version. The default theme is
    `github-auto`.
  - `themes.sh` also installs `dashboard.tmpl`, the home page of a signed-in
    user. It replaces a template of Gitea 29 only. With a different major
    version, Gitea shows its own home page. Then compare the template with the
    new one of Gitea, and change the version in `themes.sh`. A signed-out
    visitor gets the login page (`LANDING_PAGE=login`).
- Gitea Actions runs the jobs of the private projects in `typhon`. GitHub
  runs the workflows of `homelab-iac`. The owner chose this on 24 December
  2026.
  - A new repository has Actions on. A mirror has Actions off, so a workflow of
    GitHub does not run two times. Do not turn it on for a mirror.
  - Gitea Runner (`apps/gitea-runner/`) makes one pod for each job, two at a
    time. The pods run on `typhon-w-5` only, which has the label and the taint
    `homelab/ci`. No app runs there.
  - A job pod is root in its own user namespace (`hostUsers: false`), and never
    privileged. The owner chose no privileged pods on 24 December 2026. Talos
    allows user namespaces on `typhon-w-5` only.
  - A job has no Docker daemon. So a Docker action and a `docker://` step do
    not work. A job that needs Xcode, for example `multica-ios.yml`, stays on
    GitHub.
  - A job with the label `ios` builds an iOS app on Linux, with no Xcode. The
    owner chose this on 1 January 2027, for personal use only. Hypnos uses it.
    - The job reads the iOS SDK, the Swift toolchain, and `accord` at `/opt/ios`,
      from the claim `ios-tools`. Do not put them in an image, because each image
      in the registry is public.
    - After an update of the SDK on the desktop, run `scripts/ios-tools.sh`. It
      writes the tools to the claim.
  - A job with the label `ubuntu-kvm` gets `/dev/kvm` through
    `kvm-device-plugin` (`squat.ai/kvm`, one job at a time), with no privileged
    container. It can boot a temporary QEMU VM for tests that need Docker or
    systemd. Its network still obeys the `CiliumNetworkPolicy` of `gitea-jobs`.
  - A job builds an image with rootless BuildKit (`apps/buildkit/`). In the
    workflow, give `docker/setup-buildx-action` the `driver: remote` and the
    `endpoint: ${{ env.BUILDKIT_ENDPOINT }}`. All jobs share its build cache.
  - The jobs reach the internet on TCP 80 and 443, the cache of the runner, and
    BuildKit. They do not reach the LAN, the tailnet, or another app. Ask the
    owner before you give a job more.
  - The image of a job has no Rust, Go, or Java. The workflow installs them.
  - Gitea and the runner read the same `GITEA_RUNNER_REGISTRATION_TOKEN`, each
    from its own SOPS file. The registration is on `local-path`.
- The images of our own apps are in the registry of Gitea, as
  `git.buildwithcaleb.com/caleb/<name>:<version>`. The owner chose this on
  24 December 2026.
  - `typhon` pulls them with no login. The registry ignores the visibility of the
    repository, so the image of a private repository is also public. Do not put
    a secret in an image.
  - The workflow `images.yml` on GitHub finds each new version, and commits it to
    `main` with no approval. The release script of an app starts it with
    `gh workflow run images.yml`. It has no schedule, because the owner does not
    want one.
    The image in `typhon-cluster/` needs the form `<version>@sha256:<digest>`.
  - A version that needs a different change in `typhon-cluster/` needs that
    change on `main` first.
  - A push to the registry needs a token with the scope `write:package`. One
    token is for all projects. It is in the keyring of the desktop, with the
    attribute `service patchbay-registry`.
  - When Gitea is down, a node with no copy of an image cannot start its app.
- Patchbay is at `patchbay.buildwithcaleb.com`, with no Pangolin login. It
  connects the two Poly Edge B10 phones at work to RustPBX. The owner tests it.
  - Patchbay has its own login, so its Pangolin resource has `sso-enabled:
    false`. While no account exists, the server writes a setup code to its log
    at each start (`kubectl -n patchbay logs deploy/patchbay -c patchbay`). The
    owner uses the code to make the password account.
  - The SSO is optional, and the owner configures it in the page, not in this
    repository. Use a Pocket ID client with the callback URL
    `https://patchbay.buildwithcaleb.com/api/auth/sso/callback`, and the group
    `homelab_admin`.
  - If the password is lost, run `kubectl -n patchbay exec deploy/patchbay -c
    patchbay -- /patchbay-server reset-password <name>`. It prints a new one.
  - A bridge next to each phone (a Raspberry Pi) dials in with iroh, on a
    direct path or through the relay on `hermes`. No port is open on
    `typhon`. The phones reach RustPBX only.
  - In a call, the two bridges also connect to each other with iroh and send
    the voice there, directly or through the relay. RustPBX still controls the
    call. This path needs version 0.4.0 or later on the two bridges. The page
    shows it.
  - RustPBX must not change the sound in a packet, or the bridges do not use
    this path. After an update of RustPBX, run `test/latency.sh` in the
    repository `patchbay`.
  - Patchbay manages the phones since version 0.5.0. Each phone gets a random
    admin password (user `admin`) and SRTP off in its settings. With SRTP on,
    RustPBX sends no sound. A phone reads its settings at a restart only.
  - The page restarts a phone, and resets it to the factory settings. "Finish
    Setup" gives one phone internet through its bridge for 10 minutes, for the
    setup at Poly. The phone cannot reach the network of the bridge.
    This needs version 0.5.0 or later on the bridge.
  - Version 0.6.0 adds the pages "Groups", "Sounds", and "Phone Settings". The
    two bridges also need version 0.6.0 for ringtones and announcements.
    - A call to 600 rings all phones. `*80` and an extension is intercom, and
      `*01` speaks on the other phones. 700 to 799 are the numbers of agents.
    - Patchbay writes the ring groups to the volume `queues`, and RustPBX reads
      them there. `config.toml` is a copy of `deploy/rustpbx.toml` of the
      repository `patchbay`. The workflow `images.yml` copies it with each new
      version, so change it there only.
    - The bridge sends an announcement to the multicast group
      `224.1.1.100:65322` on the port of its phone. Since version 0.6.1, `*01`
      is a call that the server answers. The star code `pg1tx` of the guide of
      Poly did not work on the B10.
    - Each phone has two rights, for announcements and for intercom. The two are
      off at first. Select the phone on the page "Phones" to change them.
    - A phone that rings shows the name of the caller from the page "Phones".
      The server writes it into each call.
  - The API for voice agents is at `patchbay.buildwithcaleb.com/api/v1`, and is
    off at first. It needs the SSO of Patchbay. It accepts only access tokens of
    Pocket ID, with the audience `https://patchbay.buildwithcaleb.com/api` and
    the scopes `read`, `call`, `listen`, and `announce`. Each agent has its own
    Pocket ID client with a secret. `docs/api.md` in the repository `patchbay`
    tells how.
  - The installer is at `patchbay.buildwithcaleb.com/install`, on the same
    port as the page. To add a bridge, make a pairing code in the page. Then
    run `curl -fsSL https://patchbay.buildwithcaleb.com/install | sudo bash -s
    -- <pairing code>` on the bridge.
  - A bridge updates itself, on request or on a schedule. If the new program
    does not work, the bridge starts the old program again. A bridge older
    than 0.3.0 cannot do this. Run the install command on it one time, with no
    pairing code.
  - One pod runs Patchbay and RustPBX. RustPBX listens on loopback only, and
    asks Patchbay for each phone, so it keeps no data.
  - The SQLite database and the private key `endpoint.key` are on
    `local-path`. The database also holds the accounts, the sessions, and the
    SSO settings. A daily CronJob copies the two to
    `/lethe/k8s/patchbay/Backups`. The key is the address of the server. When
    the key is lost, pair each bridge again.
  - The source is in the repository `caleb/patchbay` on Gitea, and in
    `~/Developer/patchbay` on the desktop of the owner. An agent can commit and
    push there with no question. The owner chose this on 24 December 2026.
  - The image is `git.buildwithcaleb.com/caleb/patchbay`. `images.yml` reads
    `deploy/rustpbx.toml` with no login, so the repository must stay public.
  - To release, change the version in `Cargo.toml` and push to `main`. Gitea
    Actions checks the code, builds the image with BuildKit, runs the container
    tests in a temporary KVM VM (`scripts/vm-test.sh`), publishes the image
    with the Gitea secret `REGISTRY_TOKEN`, and starts `images.yml` on GitHub
    with the secret `DEPLOY_TOKEN` and the variable `DEPLOY_REPO`.
    `scripts/release.sh` stays for local runs on the desktop.
  - The page uses Leptos, not Rune. Its look must stay the same. `AGENTS.md` of
    that repository has the checks to run before a push.
- Shelfmark is at `shelfmark.buildwithcaleb.com`, with the Pangolin login.
  The owner tests it. It replaced Tuff and Kuayle on 11 December 2026.
  - Shelfmark searches for audiobooks and books, and downloads them. The
    owner uses it for audiobooks only.
  - Shelfmark logs in with Pocket ID (client `shelfmark`). `homelab_admin`
    gets the admin role. It does not make a new account.
  - Each audiobook goes to `/media/audiobooks/<author>/<title>/`, with a hard
    link, where Audiobookshelf finds it. A book goes to `/media/books`.
  - Torrents go through qBittorrent, with the categories `books` and
    `audiobooks`. Chaptarr uses `chaptarr`, so it does not import them.
  - Shelfmark mounts `/media` because qBittorrent reports `/media/downloads`.
  - The direct downloads of Shelfmark use the home IP, with no VPN. The
    owner chose this on 11 December 2026.
  - Shelfmark keeps its SQLite database on `local-path`. Its route has a
    timeout of 330 s, because a search can take 300 s.
- The Flux Operator manages the Flux controllers through the FluxInstance
  `flux` in `typhon-cluster/infrastructure/configs/flux/`. It has no
  `spec.sync`, because `typhon-cluster/flux/sync.yaml` keeps the source. The
  operator installs the newest 2.9 patch on its own.
  - Do not delete the FluxInstance or the HelmRelease `flux-operator`. When
    the FluxInstance goes away, the operator uninstalls Flux. The
    FluxInstance has `kustomize.toolkit.fluxcd.io/prune: disabled`.
  - The Flux Web UI is at `flux.buildwithcaleb.com`, with the Pangolin login
    in front of its Pocket ID login. The secret `flux-web-config` holds its
    OIDC client. Members of the Pocket ID group `homelab_admin` get the role
    `flux-web-admin`.
  - A GitHub webhook calls the Receiver `homelab-iac` on each push, at
    `flux-webhook.buildwithcaleb.com/hook/<path>`. Then Flux fetches the
    repository at once. The Pangolin resource has no login, because the
    Receiver checks the HMAC signature with the token in
    `webhook-token.sops.yaml`.
- A NetworkPolicy with `namespaceSelector: {}` does not let the Gateway in.
  The Gateway uses the Cilium identity `ingress`. Add a CiliumNetworkPolicy
  with `fromEntities: [ingress]`.
- The Gateway `main` uses the GatewayClass `cilium-internal`, which allows
  `10.244.0.0/16` only and allocates no NodePort. `CiliumL2AnnouncementPolicy`
  excludes the namespace `gateway`, so VLAN 20 and the tailnet cannot reach
  `10.0.20.200` directly. Each app has a `CiliumNetworkPolicy` that blocks
  private networks and limits ingress to the Gateway, Glance, and required
  peers.
- The PlanetScale Postgres of the apps is at `us-east-5.pg.psdb.cloud:5432`,
  in the database `asphodel`, with one Postgres database for each app. Each
  `DATABASE_URL` uses `sslmode=verify-full`.
  - OpenTofu manages it in `tofu/targets/asphodel/`. To add a database, add
    one entry to `local.apps` in `databases.tf`. OpenTofu makes a role and a
    database with the same name.
  - After the apply, run `tofu -chdir=tofu/targets/asphodel output -json
    app_database_urls`, and put the URL in the SOPS file of the app. The
    state keeps the password only after the create.
  - The user name in the URL has the routing suffix of the branch. Use the
    URL of the output, not the name of the role.
  - The role `tofu` owns each database. `pscale_admin` makes each app role,
    so `tofu` has no `ADMIN` on it and cannot give it a database. Grants let
    the app make its own schemas and tables.
- To add an app to `typhon`: put it in `typhon-cluster/apps/<name>/`, with an
  HTTPRoute to the Gateway `main` in the namespace `gateway` and a
  `networkpolicy.yaml` that allows the Gateway and Glance. Add the app to
  `typhon-cluster/apps/glance/networkpolicy.yaml` so Glance can check its
  health. Add a resource to `pangolin_blueprint_resources`. Its target uses
  the site `{{ pangolin_typhon_site }}`, the hostname
  `{{ pangolin_typhon_target }}`, and the port `80`.

### The file server `mnemosyne`

- Samba comes from trixie-backports. An APT pin keeps the Samba packages on
  backports, and unattended-upgrades upgrades them.
- `mnemosyne` mounts `/lethe/shares` of `gaia` with virtiofs at
  `/srv/shares`, through the directory mapping `lethe-shares`. So the VM must
  stay on `gaia`.
- Each user has the folder `/lethe/shares/users/<name>`. Samba shares it as
  `<name>`, and OpenCloud shows it. Use the Pocket ID user name.
- Samba also shares each project space of OpenCloud in `samba_spaces`.
  PosixFS keeps a space in `/lethe/shares/projects/<space ID>`. The space
  `Personal` has private data, so do not read its files.
- User 3000 (`shares`) owns each file. Samba forces this user, and OpenCloud
  runs as it.
- The shares use the SMB3 POSIX extensions, for development work. A Linux
  client mounts a share with the option `posix`. Do not add `acl_xattr`.
- OpenCloud is at `files.buildwithcaleb.com`, with no Pangolin login. It runs
  in Docker on `mnemosyne` (the role `opencloud`). Newt sends the requests
  from the Pangolin site `mnemosyne` to `127.0.0.1:9200`.
  - At home, a DNS record in UniFi gives `10.0.1.16` for
    `files.buildwithcaleb.com`. Traefik in the stack `opencloud` answers on
    `10.0.1.16:443`, with a certificate from Cloudflare DNS-01. Away from
    home, public DNS gives `hermes`. Do not put the record in Headscale.
  - It uses the PosixFS driver in collaborative mode. inotify tells it about
    each change of Samba, because Samba writes through the same kernel.
  - inotify does not see a change on `gaia` or through NFS. So export
    `/lethe/shares` with NFS only read-only, and change the files only
    through Samba or OpenCloud. OpenCloud reads the other changes at its
    next start.
  - OpenCloud makes the folder of a user at the first login. It refuses a
    folder that exists already, and the user then gets no files. So the role
    `samba` does not make the folder. A new user logs in to OpenCloud before
    the first use of the share.
  - OpenCloud keeps its IDs in the extended attributes of each file, and
    `.oc-nodes`, `.oc-tmp`, and `.Trash` in each folder of a user. Samba hides
    these folders with `veto files`. Do not delete the attributes.
  - The web, desktop, and mobile apps use one Pocket ID client: a public
    client with PKCE and the custom client ID `opencloud`. WebFinger gives
    the ID to the apps (`OC_OIDC_CLIENT_ID`). The owner made the client by
    hand. A desktop app older than 4.0 does not read WebFinger, so it does
    not work.
  - The role comes from the claim `groups`: `homelab_admin` gets `admin`, and
    `opencloud_users` gets `user`. A user in neither group cannot log in.
  - `opencloud init` wrote the secrets of OpenCloud to
    `/opt/stacks/opencloud/config/opencloud.yaml` at the first start. The
    accounts, the search index, and the thumbnails are in
    `/opt/stacks/opencloud/data`.
- Run its playbook by hand. No pipeline reaches it.

### The SIEM server `argus`

- `argus` runs Wazuh 4.14: the manager, the indexer, and the dashboard on one
  VM, with 4 vCPU and 8 GiB. The RackNerd VPS `iris` is too small for it.
- The role `wazuh_server` runs the installation assistant of Wazuh one time.
  The assistant makes the certificates and the passwords. Ansible then sets
  the heap of the indexer and the enrollment password.
- The passwords of the indexer users and of the API are in
  `/root/wazuh/wazuh-install-files.tar` on `argus`. The user `admin` logs in
  to the dashboard.
- APT holds each Wazuh package, so an unattended upgrade does not change the
  version. To upgrade, change `wazuh_server_version` and
  `wazuh_agent_version` together. Upgrade the server first, because an agent
  must not be newer than the manager.
- The role `wazuh_agent` puts the agent on the Proxmox nodes, `mnemosyne`,
  `dionysus`, and `hermes`. Each agent sends its events to `10.0.1.18` on TCP `1514`, and
  enrolls on TCP `1515` with `wazuh_enrollment_password`. `argus` has no agent,
  because the manager watches its own host. Talos nodes get no agent.
- `hermes` joins the tailnet as `tag:hermes` only for Wazuh. Its Wazuh agent
  uses the tailnet address of `argus`, `100.64.0.112`. The policy gives
  `tag:hermes` TCP `1514` and `1515` on `tag:siem`, and nothing more.
  - `playbooks/hermes_tailnet.yml` runs after `headscale.yml`, because
    Headscale must have the tag in its policy before it makes the join key.
    The pipeline of `hermes` applies it.
- The dashboard is at `wazuh.buildwithcaleb.com`, with the Pangolin login in
  front of its Pocket ID login. The VM has the tag `tag:siem`, and the
  tailnet also reaches it at `https://argus.vnet.buildwithcaleb.com`.
  - The role `newt` runs Newt on `argus` as the Pangolin site `argus`. The
    target is `https://127.0.0.1:443`. Traefik does not check the self-signed
    certificate. Newt does not accept Pangolin clients.
  - Members of the Pocket ID group `homelab_admin` get the role `all_access`.
    The owner made the Pocket ID client by hand, with PKCE off. Its callback
    URL is `https://wazuh.buildwithcaleb.com/auth/openid/login`.
  - The indexer reads its security settings from an index. After a change to
    `config.yml` or `roles_mapping.yml`, a handler loads the file with
    `securityadmin.sh` and the admin certificate.
  - Each user of the dashboard calls the API of the manager as `wazuh-wui`
    (`run_as: false`). Only admins log in, so a role for each user gives
    nothing.
  - The user `admin` still logs in with its password, for when Pocket ID is
    down.
- Run its playbook by hand. No pipeline reaches it.

### The agent server `daedalus`

- `daedalus` runs Claude Code, Codex, OpenCode, and Antigravity for Multica, with
  4 vCPU, 4 GiB of RAM, and 8 GiB of swap. The owner chose `hyperion` for it on
  25 December 2026, and accepts that the RAM of `hyperion` is overcommitted.
- The role `multica_agent` configures it. The user `agent` (2000) runs the
  daemon `multica-daemon` and each agent. It has no sudo. To become this user,
  run `sudo -iu agent` as `caleb`.
- The owner logs in by hand, one time for each: `multica login --remote`,
  `claude auth login`, `codex login --device-auth`, `opencode auth login`,
  `agy login --no-browser`, and `gh auth login`. `gt` (Gitea) needs no token. It
  signs with the SSH key: `gt auth login --host git.buildwithcaleb.com --ssh-key
  ~/.ssh/id_ed25519 --credential-store file`. A new VM needs these logins again.
  The VM has no backup.
- An agent runs each command with no question. So the VM holds no secret of the
  homelab. The firewall (`agents-firewall`) blocks the LAN, the tailnet, and
  IPv6 for each user with an ID of 1000 or higher. `tag:agents` is the source of
  no grant. Ask the owner before you give the agents more.
- It has no Wazuh agent, because that needs a way from this VM to `argus`.
- The web servers of the agents are at
  `http://daedalus.vnet.buildwithcaleb.com:<port>`, on the tailnet only. The
  firewall sends each port from 1024 to Caddy, and Caddy sends the request to
  the same port on `localhost`. Port `19514` is refused, because the daemon
  gives git credentials there.
- The previews use HTTP on purpose. The browser then does not send the secure
  cookies of `buildwithcaleb.com` to a page of an agent.
- `agent` runs Docker without root. mise installs the agents and the
  languages, and `agent-tools-upgrade.timer` upgrades them each Sunday at
  02:30 CT.
- Run its playbook by hand. No pipeline reaches it.

### The game server VM `dionysus`

- `dionysus` has 12 vCPU, 12 GiB of RAM, and a disk of 200 GB. `theia` has 16
  GiB of RAM, so it has no space for one more large VM.
- The role `calagopus_wings` installs Wings and its firewall. Wings runs each
  game server in Docker. The panel writes `/etc/calagopus-wings/config.yml` when
  the owner pairs the node. The files of the servers are in
  `/var/lib/calagopus-wings`.
- Each game server has its own name, `<server>.play.buildwithcaleb.com`. The
  owner chose this on 26 December 2026. The wildcard DNS record gives each name.
  - The public ports are `25565` to `25574`, TCP and UDP. The path is Gerbil,
    Traefik, the Pangolin site `dionysus`, and Docker.
  - Port `25565` is for mc-router (`ansible/stacks/mc-router/`). So do not make
    an allocation with this port. The servers use `25566` to `25574`.
  - A Minecraft Java player gives the name only, with no port. Minecraft Java
    sends the name, and mc-router sends the player to the server with that name.
    The admin sets two labels on the server in the panel: `mc-router.host` is the
    name, and `mc-router.port` is the port of the allocation. A change starts to
    work at the next start of the server.
  - Other games do not send the name. So a player gives the name and the port. The
    port selects the server, and each name works.
  - Make each allocation in the panel with the IP `0.0.0.0` and the alias
    `<server>.play.buildwithcaleb.com`.
  - Do not add an SRV record below `play.buildwithcaleb.com`. It stops the
    wildcard for `play` and for that server.
  - mc-router reads the containers through a proxy of the Docker socket, which
    refuses each write. `games-firewall` lets its user (`25565`) reach the
    containers only.
  - A game server does not see the IP of a player. So a ban by IP does not work.
  - `pangolin_game_ports_first` and `pangolin_game_ports_last` in
    `host_vars/hermes` set the range. Gerbil, Traefik, and the blueprint use
    them. A change starts Gerbil again, which stops each public service for a
    moment.
- A game server runs mods of third parties. The firewall (`games-firewall`)
  blocks the LAN, the tailnet, and IPv6 for each container. `tag:games` is the
  source of no grant. Ask the owner before you give the game servers more.
- The Pangolin site `dionysus` is a basic WireGuard site (the role
  `pangolin_wireguard`). `pangolin_dionysus_address` in `group_vars/all` holds its
  tunnel address, for the tunnel and for the blueprint.
  - The firewall of Tailscale drops each packet of this tunnel to the host, because
    the tunnel uses `100.64.0.0/10`. So `tailscale_netfilter_mode` is `off` here, and
    `games-firewall` limits the tailnet and the tunnel.
  - The tunnel reaches mc-router and the ports of the game servers only.
- SFTP is on port `2022`, on the LAN and the tailnet only.
- The files of the game servers have no backup out of the VM. Do not add
  `dionysus` to the group `homelab_backup`, because the group gives the R2 keys of
  the other hosts.
- Run its playbook by hand. No pipeline reaches it.

### The UPS of `pantheon`

- The Eaton 5PX 1500 supplies the four nodes of `pantheon`. `atlas` is in a
  different room and does not use it.
- The role `nut` configures NUT. `gaia` reads the UPS with SNMP. The other
  nodes get its state from `gaia` on TCP `3493`.
- The driver reports a low battery below 900 s of runtime or 50% of charge.
  Then `theia`, `hyperion`, and `tartarus` shut down at once, and `gaia`
  waits 90 s first.
- NUT does not stop the output of the UPS. The card of the UPS does that at
  its own low battery.
- The network card (Network-MS, client `ups44`) has the fixed address
  `10.0.1.174` in UniFi. After a move to a different network, the card
  repeated its DHCP request and never used the address. A restart of the card
  corrected it: pull it out of its slot for 5 minutes. The UPS stays on.
- Each node writes the UPS events to `/var/log/nut/events.log`. The Wazuh
  agent reads the file (`wazuh_agent_localfiles`), and the role
  `wazuh_server` has the decoder and the rules. `gaia` also writes the
  measurements to `/var/log/nut/measurements.log`.

### The admin group of Pocket ID

- Give the admin role of a new app to the Pocket ID group `homelab_admin`.
- Make a separate group only when the app needs a different set of admins.
  Tell the owner the reason.
- The group `opencloud_users` gives the role `user` of OpenCloud to the users
  who are not admins. OpenCloud refuses a user with no role.

### The accounts on each host

- `caleb` is the account of the owner, with sudo and a password. The role
  `owner_user` makes it, with the keys at `github.com/cnbrown04.keys`.
- `iac-admin` is for Ansible and the pipelines only. The owner does not log
  in with it. It has sudo with no password, and its password is locked.
- `caleb` logs in with the PIV keys (P-384, slot 9A) of the Token2, the
  YubiKey 5C Nano, and the backup YubiKey, through gpg-agent. The public keys
  are on GitHub, so `owner_user` puts them on each host. The FIDO2 keys were
  retired on 8 December 2026.
  - The PIV PIN is asked once per plug-in. After that a login needs no PIN
    and no tap (the YubiKeys want one tap, cached for 15 s).
  - `iac-admin` keeps its key in 1Password.
  - git signs with the same PIV keys. The dotfiles of the owner hold that
    setup, not this repository.
- Each user has a different key. Do not give one key to two users.
  - `iac-admin` has the key in `ansible/iac-admin-key.pub`. Its private key
    is in 1Password. `hermes` also has the pipeline key.
  - The key of `iac-admin` works only from
    `ssh_key_sources`: the LAN and the tailnet. On `hermes`, the list holds
    the tailnet only, because the home IP of the owner changes often. From
    home, run a playbook of `hermes` with `-e ansible_host=100.64.0.117`.
  - `owner_user` drops the key of `iac-admin` from the
    keys at the URL. So a copy on GitHub does not change the access.
  - Do not put the key of `iac-admin` on GitHub. A key
    on GitHub can also push to the repositories of the owner.
  - The user `agent` on `daedalus` has its own key, on the GitHub and Gitea
    accounts of the owner. So the agents can push to each repository, also to
    `homelab-iac`. The owner chose this on 25 December 2026. `owner_user` refuses
    this key (`owner_user_agent_ssh_key`), so it logs in to no host. After a
    rebuild of `daedalus`, change the key there first, and then on the accounts.
- On `mnemosyne`, `caleb` is also the Samba user. The Samba role does not
  change the account.

### The services on `hermes`

`*.buildwithcaleb.com` has a wildcard DNS record to `hermes`.

| Name | Service | Route |
| --- | --- | --- |
| `vpn.buildwithcaleb.com` | Headscale 0.29, a system service on `10.200.0.1:8085` | Traefik file route |
| `pangolin.buildwithcaleb.com` | Pangolin Enterprise Edition, with Traefik and Gerbil | Traefik file route |
| `auth.buildwithcaleb.com` | Pocket ID, the SSO provider | Pangolin resource, no Pangolin login |
| `headplane.buildwithcaleb.com` | Headplane | Pangolin resource, no Pangolin login |
| `dockge.buildwithcaleb.com` | Dockge | Pangolin resource, Pangolin login |
| `relay.buildwithcaleb.com` | iroh relay, for Patchbay only | Traefik TCP route, TLS passthrough |

- The Docker network `pangolin` has the subnet `10.200.0.0/24`. Headscale
  listens on its gateway. A UFW rule lets the network reach it.
- The iroh relay (the role `iroh_relay`) carries the calls of the desk phones
  when their network has no direct path to `typhon`. The public relays of iroh
  limit the traffic, and a call lost 22% to 48% of its sound.
  - The relay gets its own Let's Encrypt certificate with TLS-ALPN-01, through
    the TCP route. This works only while no resolver of Traefik uses
    `tlsChallenge`. Do not make a Pangolin resource for this name.
  - UDP `7842` is public. An endpoint finds its public address there, which
    the direct path needs.
  - The relay accepts only an endpoint with the token `iroh_relay_token`. The
    Secret `relay` of Patchbay has the same token. Each pairing code holds
    it, so after a change of the token, pair each bridge again.
- MagicDNS gives each node `<host>.vnet.buildwithcaleb.com`. Personal devices
  log in to Headscale with Pocket ID. Headscale and Headplane share the Pocket
  ID client `VPN`.
- `pangolin_blueprint_resources` in `host_vars/hermes/main.yml` defines the
  Pangolin resources. The `pangolin_blueprint` role sends it to the
  integration API of Pangolin.
- Pocket ID runs as user 1000. Its folder `data` has two databases,
  `pocket-id.db` and `francis.db` (settings and sessions). Restore the two
  together, with the same `ENCRYPTION_KEY`. The folder `cache` needs no backup.
- restic backs up the data of `hermes` each day at 03:30, to the R2 bucket
  `homelab-hermes-backup`. `/etc/restic/backup.env` holds the settings. Start
  a backup with `sudo systemctl start backup.service`.

### The automatic reboots

- A host reboots on its own only when an installed update needs a reboot.
  The owner chose this on 1 November 2026. Do not add a reboot at a fixed
  interval.
- The role `reboot_if_needed` runs a weekly check on each Proxmox node, VM,
  and `hermes`. It reboots for a newer kernel, for `/run/reboot-required`,
  or for a package in `reboot_if_needed_packages` that changed after the
  boot.
- The VMs and `hermes` do their check on Sunday from 03:00 CT. The Proxmox
  nodes do their check on Wednesday from 03:00 CT, with `gaia` last. A
  node of `pantheon` does not reboot while a node of the cluster is down.
- The reboot of a Proxmox node stops its VMs, and `onboot` starts them
  again. The VF of `hyperion` kept the IOMMU group `10` in each boot, so
  `typhon-w-3` starts with no manual step.
- unattended-upgrades on a Proxmox node installs only Debian-Security. So
  the check on a Proxmox node first installs the newest Proxmox kernel
  (`reboot_if_needed_proxmox_kernel`). Only `proxmox-default-kernel` and
  `proxmox-kernel-<series>` change. The rest of Proxmox VE stays manual.
- The Talos nodes have no check. A Talos kernel comes only with
  `talosctl upgrade`, which drains and reboots each node itself.

### Decisions

These decisions are closed. Ask the owner before you re-open one.

1. **Use OpenTofu, not Terraform.**
2. **Each tool does one job.** OpenTofu manages Proxmox guests and the
   PlanetScale Postgres. Ansible configures hosts. Do not create a VM with
   Ansible. Do not manage a VPS with OpenTofu. The owner gave PlanetScale to
   OpenTofu on 11 October 2026.
3. **Use GitHub-hosted runners only, for this repository.** A job joins the tailnet as an ephemeral
   node with `tag:github-actions`. Headscale is the control server, on
   `hermes`, out of the homelab. Use the public DERP relays of Tailscale.
4. **Headscale must not depend on the Pangolin app.** A Pangolin resource sends
   each request through the badger middleware, which fails when the Pangolin
   app is down. So Headscale keeps its Traefik file route.
5. **Pocket ID is always a Pangolin resource.** Pangolin keeps its local login,
   so the owner can log in when Pocket ID is down.
6. **The state is remote and encrypted,** in R2, with OpenTofu state
   encryption.
7. **SOPS and age encrypt the secrets.**
8. **A human approves each apply,** through a GitHub environment.
9. **The policy of the tailnet:** `tag:github-actions` gets TCP `8006` on
   `tag:proxmox` only. Personal devices get each node and port.
10. **The baseline of a Proxmox node:** SSH with keys only (root keeps key
    login, for the cluster), the kernel settings of `sysctl_hardening`, and
    automatic Debian security updates only. No Fail2ban, CrowdSec, or UFW.
    The `proxmox_web` role adds the web certificate, port 443, and SSO. The
    owner logs in as `caleb`, with a key. The owner chose opkssh on
    10 October 2026, and returned to keys on 22 October 2026.
11. **Dockge is the Compose manager.** Ansible deploys each stack. Dockge does
    not.
12. **The Proxmox web UI:** an nftables rule sends port 443 to 8006. ACME uses
    the Cloudflare DNS-01 challenge, with the account `caleb@auburn.edu`.
    Members of the Pocket ID group `homelab_admin` get the role
    Administrator. `pocketid` is the default realm on the login page.
    `root@pam` stays as the fallback login. Run the role by hand: no pipeline
    reaches the nodes.
13. **Use a basic WireGuard site for Pangolin, not Newt.** Use Newt only when
    WireGuard cannot do the job, for example in Home Assistant OS. The owner chose
    this on 26 December 2026. `argus` and `mnemosyne` still use Newt.

### The repository

```text
tofu/modules/{vm,lxc}/      # one guest each
tofu/targets/{atlas,pantheon}/  # one root and one state each; guests are data in vms.tf and containers.tf
tofu/targets/asphodel/      # the PlanetScale Postgres asphodel; databases are data in databases.tf
ansible/inventory/          # hosts.yml, group_vars/{all,proxmox_nodes}, host_vars/hermes
ansible/playbooks/          # site, hermes, headscale, hermes_tailnet, pangolin_resources, stacks, proxmox_nodes, proxmox_bootstrap, mnemosyne, argus, daedalus, dionysus, vm_retire
ansible/roles/              # one job each
ansible/stacks/             # Compose files
secrets/tofu.sops.yaml      # R2 keys, state passphrase, Proxmox API tokens, PlanetScale service token
scripts/tofu-env.sh         # exports the OpenTofu secrets of one target
scripts/vps-harden.sh       # the first bootstrap of a new VPS
scripts/vm-rebuild.sh       # destroys a VM of pantheon and makes it again
scripts/readme-services.sh  # makes the service map of README.md
scripts/images-update.sh    # finds new versions of our own images for typhon
scripts/multica-image.sh    # builds the images of Multica with scripts/multica.patch
.github/workflows/          # ansible-hermes, tofu, tofu-target, typhon, lint, tailnet-check, readme-services, images, multica-ios
typhon-cluster/talos/       # talconfig.yaml, talsecret.sops.yaml; clusterconfig/ is ignored
typhon-cluster/flux/        # the entry point of Flux; the order of the Kustomizations
typhon-cluster/infrastructure/{controllers,configs}/  # the base services, for Flux
typhon-cluster/apps/        # one folder for each app
```

To add a guest, add one entry to `vms.tf` or `containers.tf`. Do not write a
new resource block.

To make a VM of `pantheon` again, run `mise run rebuild -- <host>`. The VM
needs an entry in `vms.tf` and a playbook `<host>.yml`. The script refuses the
protected stateful VMs `mnemosyne`, `argus`, and `dionysus`. It plans the replacement and
asks for the name of the VM. Then it applies the plan, deletes the old node in
Headscale and the old agent in Wazuh (`playbooks/vm_retire.yml`), trusts the
new host key, and runs the playbook. It deletes the disk of the VM.

To add a service on `hermes`: put its Compose file in `ansible/stacks/<name>/`,
add `<name>` to `hermes_compose_stacks`, join the network `pangolin`, publish
no port, and add a resource to `pangolin_blueprint_resources`.

To add a host: a new VPS runs `scripts/vps-harden.sh`, then the play with
`-e ansible_user=caleb` one time. Give that run the key of `caleb` with
`-e ansible_ssh_private_key_file=<file>`, because `iac-admin` has no key on
the VPS yet. Also give it `--ask-become-pass`, with the password in
`~/.du_initial_sudo_password` of `caleb`. Then `owner_user` sets the
password of SOPS.
- `scripts/vps-harden.sh` runs du_setup at a fixed commit, with no
  question. du_setup writes `10-hardening.conf`, and `ssh_hardening` writes
  `00-hardening.conf` and deletes `10-hardening.conf` and `99-hardening.conf`.
- To upgrade du_setup, change `DU_SETUP_COMMIT` and `DU_SETUP_SHA256`
  together. Renovate does not bump them.

A new Proxmox node runs
`playbooks/proxmox_bootstrap.yml` as root, then `playbooks/proxmox_nodes.yml`.
Add the node to `hosts.yml` first, and to the group `pantheon` for the
cluster.

`mise.toml` holds each tool version. Renovate bumps the versions. Do not
change a version by hand.

### Working with the owner

- The agent can run a playbook with `--check`. The owner approves the key in
  1Password. The
  agent runs a playbook without `--check` only when the owner
  asks for it. For a command as root outside Ansible, give the owner the
  exact command, and ask for the output.
- Give numbered steps with complete commands. After a change of plan, give the
  complete list of steps again.
- Write each command for the owner to run from the root of the repository.
  Do not use `cd`.
- The owner pushes to `main` directly. Each push to `ansible/` or `tofu/`
  starts a pipeline that waits for the approval of the owner.

### Commands

```sh
# Ansible. mise sets ANSIBLE_CONFIG to ansible/ansible.cfg.
ansible-playbook ansible/playbooks/hermes.yml --check --diff
ansible-playbook ansible/playbooks/proxmox_nodes.yml --check --diff

# OpenTofu
source scripts/tofu-env.sh atlas
tofu -chdir=tofu/targets/atlas plan

# The same checks as mise tasks. Put more flags after --.
mise run check:hermes -- --tags pangolin
mise run plan:pantheon
```

### The pipelines

- `ansible-hermes.yml`: a pull request runs lint and syntax check only, with
  no secrets. On a push to `main`, lint and a check with `--diff` run in two
  jobs at the same time. An apply follows only when the lint passes and the
  check shows a change, and it waits for approval in the environment `hermes`.
  Then a second check must show no change. A run by hand with `force` applies
  also with no change, because a check does not run `command` tasks.
- `tofu.yml`: a pull request runs lint and validate only, with no secrets. On
  a push to `main`, a plan of each target runs. A plan with changes waits for
  approval in the environment `atlas`, `pantheon`, or `asphodel`. The job of
  `asphodel` does not join the tailnet. Then the job applies the saved plan,
  and a new plan must show no change. A plan with no change needs no approval.
- After a failed apply, start a new run. The saved plan is stale.
- A change to `mise.toml` starts `ansible-hermes.yml`, `tofu.yml`, or
  `typhon.yml` only when it changes a tool of that workflow. The action
  `.github/actions/changes` makes this decision.
- `typhon.yml` builds each Flux path and validates it with kubeconform. It
  does not deploy. Run talhelper and talosctl by hand. Flux in the cluster
  pulls from GitHub.
- `lint.yml` runs shellcheck, and checks that each SOPS file is encrypted. It
  runs for each change.
- `images.yml` runs `scripts/images-update.sh` after a release, and commits each
  new version of our own images. To start it by hand, run
  `gh workflow run images.yml`. It never goes back to an older version.
  Do that by hand, and delete the bad version in Gitea first.
- `readme-services.yml` runs `scripts/readme-services.sh` after a change to
  it, and commits the service map in `.github/assets/`. When you add, move,
  or delete an app, a VM, or a host, change the lists in that script too. Do
  not change the SVG files by hand.
- Each job installs its tools with `.github/actions/mise-install`. Its cache
  key uses only the versions of those tools, so a bump of a different tool
  does not empty the cache.
- Renovate puts each patch update, and each minor update of version 1.0 or
  later, in one pull request with the branch `renovate/safe-updates`. A
  major update, a minor update before 1.0, a minor update of Python, Talos,
  Kubernetes, Gateway API, Cilium, and `ansible-core` with Mitogen keep their
  own pull requests. Renovate holds Kubernetes at `1.37.x` and Gateway API at
  `v1.7.x` until Cilium supports the next minor release.
- mise does not compile Python. Renovate waits 7 days for a new Python, so a
  precompiled build exists. It waits 3 days for each other bump of code that
  the pipelines run with the secrets.
- Each Monday at 12:00 UTC, `ansible-hermes.yml` and `tofu.yml` look for
  drift. The run fails when the check or the plan shows a change. It does not
  apply.
- In `ansible-hermes.yml`, the lint job gets no secret. Only the steps that
  use `SOPS_AGE_KEY` get it.
- The Proxmox nodes are not in a pipeline, because the tailnet policy blocks
  SSH. Run their playbook by hand. The owner chose this on 28 September 2026.
  Do not open SSH to `tag:proxmox` for a pipeline. OpenTofu still deploys the
  guests through the API.

### Secrets

- SOPS files:

  | File | Content |
  | --- | --- |
  | `secrets/tofu.sops.yaml` | R2 keys, state passphrase, Proxmox API tokens, the PlanetScale service token |
  | `ansible/inventory/group_vars/all/secrets.sops.yml` | The hash of the sudo password of `caleb`, the enrollment password of Wazuh |
  | `ansible/inventory/group_vars/proxmox_nodes/secrets.sops.yml` | The Cloudflare DNS token, the Proxmox OIDC client |
  | `ansible/inventory/group_vars/pantheon/secrets.sops.yml` | The passwords of the NUT users |
  | `ansible/inventory/group_vars/homelab_backup/secrets.sops.yml` | The R2 endpoint, R2 keys, and restic password for `homelab-backup` |
  | `ansible/inventory/host_vars/gaia/secrets.sops.yml` | The `os:etcd:backup` talosconfig of `typhon-cp-1` |
  | `ansible/inventory/host_vars/hermes/secrets.sops.yml` | The secrets of the services on `hermes`, the backup keys |
  | `ansible/inventory/host_vars/mnemosyne/secrets.sops.yml` | The password of each Samba user, the secret of the Newt site `mnemosyne` |
  | `ansible/inventory/host_vars/argus/secrets.sops.yml` | The Wazuh OIDC client secret and the secret of the Newt site `argus` |
  | `ansible/inventory/host_vars/dionysus/secrets.sops.yml` | The private key of the WireGuard site `dionysus` |
  | `secrets/typhon-age-key.sops.yaml` | The private age key of `typhon`. Flux uses it as the secret `sops-age`. |
  | `typhon-cluster/talos/talsecret.sops.yaml` | The secrets of Talos. The owner key only. |

- GitHub secrets: `SOPS_AGE_KEY`, `HEADSCALE_AUTHKEY`, and `HERMES_SSH_KEY`.
  `SOPS_AGE_KEY` holds a dedicated CI age key that decrypts only
  `secrets/tofu.sops.yaml`, `ansible/inventory/host_vars/hermes/secrets.sops.yml`,
  and `ansible/inventory/group_vars/all/secrets.sops.yml`.
  `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `TOFU_STATE_PASSPHRASE`, and
  `ANSIBLE_BECOME_PASSWORD` are not used.
- `HEADSCALE_AUTHKEY` is a reusable, ephemeral pre-auth key with
  `tag:github-actions`. It expires on 24 September 2036.
- Headplane gets its Headscale API key from Ansible. Ansible makes a new key
  when less than 365 days remain.
- Do not print a secret. Change a SOPS value with `sops set`. In a command for
  the owner, put `!` in single quotes, because bash history expansion breaks
  it in double quotes.

### Lessons

- Use the tailnet IP of a Proxmox node, not its MagicDNS name. Runners use
  `--accept-dns=false`, and public DNS sends `*.vnet.buildwithcaleb.com` to
  `hermes`.
- Ansible gathers the facts of a host one time for each run
  (`gathering = smart`), and keeps them for 30 minutes. Each play gathers
  `min` and `network` only. A task that needs facts after a change runs
  `ansible.builtin.setup` itself. Delete `~/.cache/ansible/facts/homelab-iac`
  to clear the cache.
- Ansible uses the Mitogen strategy (`mitogen_linear`). mise installs Mitogen
  in the environment of `ansible-core` with `uvx_args`. Renovate bumps the two
  in one pull request. ansible-core deprecates third-party strategy plugins.
  If Mitogen fails, delete `strategy_plugins` and `strategy` from
  `ansible.cfg`. Each task still works without Mitogen, but more slowly.
- Use the canonical value of a ZFS property, for example `acltype: posix`
  and not `posixacl`. With an alias, each check shows a change.
- A `proxmox_download_file` has `overwrite = false`. The file name holds the
  version. With `true`, each refresh asks the URL for the size, and the Talos
  Image Factory took more than 2 minutes.
- In a check run, `command` tasks do not run. Give a read-only task
  `check_mode: false`. A task or handler for a service that the check run did
  not install must skip in check mode.
- A template replaces a file with a new file. A single-file bind mount keeps
  the old file, so a container must restart after the change.
- `hermes` starts sshd from a socket. Each new connection reads the files at
  once, so validate an SSH file (`sshd -t -f %s`) before it goes in place.
- The Headscale `base_domain` must not be the host name of `server_url`, or a
  parent of it.
- Proxmox VE 9 keeps the host key of each node in
  `/etc/pve/nodes/<node>/ssh_known_hosts`. A manual SSH test between nodes
  must use that file.
- The Proxmox API token cannot change a raw USB or PCI device, make a
  privileged container, add a bind mount, or set a feature flag other than
  `nesting`.
- A VM with no `cpu` line runs `qemu64`. Proxmox makes tags lowercase.
- A Pangolin blueprint cannot delete a resource. Delete it in the UI.
- Pangolin 1.28 shows a wrong config after you regenerate the key of a basic
  WireGuard site. The server saves the new key only, so the address does not
  change. The `PublicKey` in the config is the key of the site, not of Gerbil.
  Take the private key only.
- A blueprint does not send the allowed IP of a basic WireGuard site to Gerbil
  (Pangolin 1.28). So the first target of a new site gives "no route to host".
  Gerbil reads the allowed IPs at its start. Until then, set the IP by hand:
  `sudo docker exec gerbil wg set wg0 peer <public key> allowed-ips <address>/32`.
- A blueprint finds a site by its identifier, not its name. Pangolin gives a new
  site a random identifier. Change it in the UI before the first apply.
- Color codes in Ansible output break `grep` in a workflow. Turn off color.
- The repository is public, so each pipeline log is public. GitHub does not
  mask a value that SOPS decrypts. If a task writes a SOPS value to a file,
  give the task `no_log: true`.
- A copy of a live SQLite file can be broken. The backup script uses
  `sqlite3 .backup` first.
- ACME for a `.vnet` name must use DNS-01. The public wildcard record sends
  the name to `hermes`, so HTTP-01 fails.
- The OpenID client of Proxmox has no PKCE, so its Pocket ID client has PKCE
  off. Proxmox names an OIDC group `<group>-<realm>`, from the group name, not
  the display name.
- The Proxmox web UI keeps the permissions of a user until the page loads
  again. After a change of groups, reload the page.
- The OpenTofu token `tofu@pve!homelab-iac` has no privilege separation. It
  uses the permissions of the user `tofu@pve` only, so give each access rule
  to the user. The user has the custom role `IaCProvisioner` on `/`.
- A download from a URL to Proxmox storage needs `Sys.AccessNetwork`. It is
  in `IaCProvisioner`. Do not give `Sys.Modify` for this.
- The delete of a file in storage needs `Datastore.Allocate`. `tofu@pve`
  has the role `PVEDatastoreAdmin` on `/storage/local` only, so a new image
  can replace the old file. The owner chose this on 10 October 2026.
- Samba on `mnemosyne` does not see a change that another process makes, for
  example OpenCloud. So `smb.conf` turns off oplocks and leases. With a
  lease, a client shows an old folder list.
- Do not put `sslrootcert=system` in the `DATABASE_URL` of an app. The `pg`
  driver of Node.js reads it as a file path and fails. Only libpq (`psql`,
  `pg_dump`) needs it, so the backup job sets `PGSSLROOTCERT=system`.
- Do not push an image from home to the public address of Gitea. The missing
  layers give many 404 answers, and CrowdSec on `hermes` then bans the home IP.
  Then each service of the homelab is down, and Headscale too.
  `scripts/multica-image.sh` pushes through `kubectl port-forward`. To delete a
  ban, run `sudo cscli decisions delete --ip <IP>` on `hermes`, through the
  tailnet.
- A cancelled plan in `tofu.yml` keeps its state lock. The next plan waits for 5
  minutes, then fails. Release it with `tofu force-unlock <ID>`.
- A GitHub release can come before its container image. Before you pin a
  tag, make sure that the registry has it.
- If the Cilium operator starts while the Kubernetes API is down, it starts
  with no Gateway API controller. The old routes still work, but a new
  HTTPRoute gets no status, and the Gateway gives `404`. After a restart of
  the control plane, delete the pods of `cilium-operator` in `kube-system`.
- The iGPU of `hyperion` (UHD 770 of the i5-13500T) decodes AV1, but it
  cannot encode AV1. It encodes H.264 and HEVC with QSV and VAAPI.
- The manager `helm` of the first Cilium install still owns some fields of
  the Cilium objects. When a new chart deletes a field, `helm-controller`
  gives up its part, but the old value stays. So set each Cilium default
  that must change in `values.yaml`. Cilium 1.20.4 deleted
  `envoy-xds-mode`, the agent kept `ads`, Envoy changed to `split`, and no
  new pod got a network.
- The annotation `glance/icon` of glance-k8s takes `di:`, `si:`, or a URL.
  It does not know `sh:`, so give a selfh.st icon as its full URL. Dynacat
  itself knows `sh:` and `auto-invert`.
- The level `restricted` refuses a probe with `host`. A sidecar that gives a
  health endpoint must listen on the pod IP.
- tailscaled sets the mode of its state folder. Put the state in a folder in
  the volume, not at the root, because the user does not own the root.
- The module `vm` sets `reboot_after_update = false`. A change that needs a
  reboot stays pending in Proxmox, and the apply gives a warning. Reboot each
  VM in turn with `qm reboot <vmid>`, which starts a new QEMU process. A
  reboot inside the guest, for example `talosctl reboot`, keeps the old
  process, so the change stays pending.
- Each VM has the balloon device (`floating` = `dedicated`), so the guest
  reports its memory to Proxmox. The balloon never shrinks the VM. Proxmox
  counts the page cache as used (Proxmox bug 7493, and Talos issue 14670 for
  the balloon in Talos), so the value is higher than `MemAvailable` shows.
- Do not use the Ubuntu 26.04 cloud image. Its initramfs (dracut) starts
  DHCP, so cloud-init cannot set the static IP. Use 24.04.
- A change to `import_from` does not replace a VM. To make a VM again from a
  new image, run `mise run rebuild -- <host>`. The address for `-replace` is
  `module.vm["<host>"].proxmox_virtual_environment_vm.this`, not the module.
- cloud-init gives `iac-admin` an SSH key and no password. Ansible deletes
  the key at the first run. Log in to the console as `caleb`.
- The first run on a new VM uses the cloud-init key, because the key of
  `iac-admin` is not on the VM yet. `ansible/cloud-init-key.pub` holds the public key. SSH gets
  the private key from the 1Password agent.
- The pool `lethe` on `gaia` has 5 disks with 4096-byte sectors (4Kn). A QEMU
  disk shows 512-byte sectors, so a pool made in a VM has its GPT at byte
  512. The host looks at byte 4096 and finds no partition. Do not wipe the
  disk. Write a new GPT with the same partition in bytes.
- The Proxmox installer ties each name `nic<number>` to a MAC address, in
  `/usr/local/lib/systemd/network/`. So a new network card gets a different name,
  and `vmbr0` has no port. Ansible does not manage `bridge-ports`. Set the new
  name in `/etc/network/interfaces` from the console, then run `ifreload -a`.
- The SFP+ ports of `gaia` (BCM57412, driver `bnxt_en`) are not tested. Reports on
  the Proxmox forum say that this chip loses its network with the kernel
  `7.0.14-20-pve`. Test the ports before you move `vmbr0` to them.

### Open work

- When Headscale 0.30 is released: run a backup first, because its database
  migration cannot be reversed. Then give the pipeline an OAuth client
  (`headscale oauth-clients create --scope auth_keys --tag
  tag:github-actions`). Put
  `tskey-client-...?baseURL=https://vpn.buildwithcaleb.com` in
  `HEADSCALE_AUTHKEY`, and add `--advertise-tags=tag:github-actions`. Keep the
  `authkey` input of the action.

### Do not

- Do not add a self-hosted runner to GitHub. The runner in `typhon` is for
  Gitea only.
- Do not commit a state file or a secret in plain text, also in the history.
- Do not give `tag:github-actions` more than the Proxmox API port.
- Do not run Headscale in the homelab.
- Do not make a Pangolin resource for `vpn.buildwithcaleb.com`.

## 5. Select the language for a backend

These rules apply when an agent writes a service. They also apply when an
agent recommends an app to self-host.

### Terms

- A **backend** is a program that runs as a service. It answers requests,
  runs jobs, or keeps a connection open. An API, a worker, a daemon, and
  server-side rendering are each a backend.
- A **frontend** is code that runs in the browser of the user.
- A **tool** is a program that a person or a pipeline starts. It stops when
  its job is complete. A tool is not a backend.

### Rules

- Write a backend in Go, Rust, C, C++, C#, Java, or Ruby.
- You can write a backend in JavaScript or TypeScript if Deno or Bun runs
  it.
- Do not write a backend in Python or PHP.
- Do not run a backend on Node.js.
- Write a frontend in JavaScript or TypeScript if you must.
- If a project has a frontend and a backend, write the backend in an
  approved language, on an approved runtime.
- Use the server part of a full-stack framework, for example Next.js, Nuxt,
  or SvelteKit, only on Deno or Bun. If the framework needs Node.js, build
  the frontend as static files, and write a separate backend.
- Look at the language and the runtime of the backend when you recommend an
  app. The language of its frontend is not important.
- If no good app with an approved language and runtime exists, you can
  recommend an app that breaks this rule. Tell the owner that the app breaks
  the rule, and give the reason for the choice.

### Exceptions

- Write a new tool in bash, or in a language of the rules above. Ansible, an
  Ansible module, a script in `scripts/`, and a step in a workflow are tools.
- Do not write Python. Use Python only when no other option exists, for
  example an Ansible module or a plugin for an app in Python. Tell the
  owner the reason.
- A plugin for an app uses the language of that app. For example, an
  integration for Home Assistant uses Python.
- The apps that run in the homelab now stay. Pangolin, Headplane, Seerr,
  Audiobookshelf, and Home Assistant are examples. Do not recommend to
  replace an app only because of this rule.
- These rules apply only when you select or recommend an app. If the owner
  names an app, the owner chose it. Do not tell the owner that its language
  or its runtime breaks this rule.

## 6. The `context/` folder

`context/` holds scratch notes for one task. Git ignores the folder, and it
stays on one machine. Read it for background. Do not commit it. If a fact must
last, put it in this file.

The owner writes the documentation of the homelab by hand. Do not add a
document to the repository unless the owner asks for it.

## 7. Keep the dashboard current

The dashboard at `home.buildwithcaleb.com` shows the state of the homelab.
It is Dynacat, a fork of Glance. The folder, the namespace, the Deployment,
and the annotations keep the name `glance`. Its config is
`typhon-cluster/apps/glance/dynacat.yml`. Each change to the homelab must
also change the dashboard in the same change.

- Dynacat reads the config of Glance. The editor in the page is off
  (`ENABLE_EDITOR=false`), because git holds the config. Change the file,
  not the page.
- Dynacat needs a writable `/app/.cache`, so the pod has an `emptyDir`
  there. Without it, Dynacat does not start.
- Each GitHub widget uses the token `github-token` from `secrets.sops.yaml`.
  It is a fine-grained token with read access to public repositories only.
  Without a token, GitHub allows 60 requests in an hour for the IP of the
  home, and the widgets need more at each start.
- YouTube can refuse the feeds to the IP of the home (404), while the feeds
  work from `hermes`. Then the widget `videos` is empty. It is not an error
  of the config.

- The widget "Alerts" (`lab-templates.alerts`) shows only problems: SMART,
  ZFS, the Proxmox nodes and storage, and Flux. The pages Home and Homelab
  show it only when it has a problem or an error.
  - Each check is a fixed subrequest. The SMART API of Proxmox takes
    `/dev/sdX` only. When a node or a disk or a pool changes, change the
    subrequests and the lines of the template together.
- When you add, move, or delete an app, a host, or a service, update each
  page of the dashboard that shows it.
- On the page "Services", give each app a site in a `monitor` widget. Give
  each site a `check-url` that the cluster can reach.
- Add the repository of each app to the `releases` widget of its page.
- Give each Deployment in `typhon` the annotations `glance/name` and
  `glance/icon`, so the widget "typhon apps" shows it.
- When you delete an app, also delete it from each widget.
- After the change, run `scripts/glance-preview.sh` and look at each page.
