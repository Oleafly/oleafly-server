<!-- The banner and screenshots load from cdn.oleafly.com, icons live in .github/readme/icons. -->

<img src="https://cdn.oleafly.com/images/org/0.5.0/server-hero.webp" alt="Oleafly Server: write together, on a server your group runs. The Admin Console overview, with a shared paper and the Share project dialog in front" width="100%" />

<div align="center">

**[Install](#install)** &nbsp;·&nbsp;
**[Server guide](https://oleafly.com/docs/collaboration/server/)** &nbsp;·&nbsp;
**[Security](https://oleafly.com/security/)** &nbsp;·&nbsp;
**[Releases](https://github.com/Oleafly/oleafly-server/releases/latest)** &nbsp;·&nbsp;
**[Get help](#get-help)**

</div>

Oleafly Server lets the people in your lab, course or research group write together in [Oleafly](https://oleafly.com) at the same time. Everyone keeps each project as real files on their own computer. The server passes changes, comments and files between them. When someone's connection drops, or they work offline for a while, their changes catch up once they're back.

You run it yourself, on a machine your group or institution controls. If you run a server, this repository is where you get it, update it and report problems.

<p align="center">
  <img src="https://cdn.oleafly.com/images/readme/0.5.0/live-comments.webp" alt="Comment threads beside the LaTeX source in Oleafly, with replies, mentions and the co-authors' cursors in the file" width="100%" />
</p>

## What the server does

<table>
  <tr>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/collab.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/docs/collaboration/">Live co-editing</a></b><br />
      <sub>Cursors, comments, suggestions and a project chat as people type. Everyone keeps real files, and offline edits catch up later.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/browser.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/docs/collaboration/browser/">Works in a browser too</a></b><br />
      <sub>Turn on browser access and co-authors can edit, comment and read the PDF without installing Oleafly.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/install.svg" width="44" height="44" alt="" /><br />
      <b><a href="#install">One-command install</a></b><br />
      <sub>One script sets up Docker, HTTPS through Caddy and your settings. Run it again to update.</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/signin.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/docs/collaboration/server-access/">Your sign-in</a></b><br />
      <sub>GitHub, your institution's OpenID Connect provider, or a link sent by email.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/roles.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/docs/collaboration/server-access/#roles-and-permissions">Roles and access rules</a></b><br />
      <sub>An allowed list, domain rules and four server roles. In each project, the owner decides who edits, reviews, comments or only reads.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/devices.svg" width="44" height="44" alt="" /><br />
      <b>Device keys</b><br />
      <sub>Every device has its own key, so a copied token is useless without it. Signing a device out takes effect at once.</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/signed.svg" width="44" height="44" alt="" /><br />
      <b>Signed changes</b><br />
      <sub>The device that makes a change signs it, and the server builds snapshots from that signed log.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/log.svg" width="44" height="44" alt="" /><br />
      <b>Security log</b><br />
      <sub>Sign-ins, refused sign-ins, admin actions and device changes, each with the IP address.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/backup.svg" width="44" height="44" alt="" /><br />
      <b><a href="#back-up">Your data, your backups</a></b><br />
      <sub>One data folder, or that folder plus an S3 bucket. Litestream can keep a continuous copy.</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/console.svg" width="44" height="44" alt="" /><br />
      <b><a href="#the-admin-console">Admin console</a></b><br />
      <sub>See the server's health, manage people and projects, and test the connection, all from inside Oleafly.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/notes.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/docs/notes/projects-and-sharing/#publish-a-read-only-copy">Published notes</a></b><br />
      <sub>Let members publish a read-only copy of a note at a public link. It's off until an admin allows it.</sub>
    </td>
    <td width="33%" valign="top">
      <img src=".github/readme/icons/nocalls.svg" width="44" height="44" alt="" /><br />
      <b><a href="https://oleafly.com/security/">No surprise connections</a></b><br />
      <sub>The server only connects to services you set up, such as sign-in, email and storage. Each release has a shell-less image and an SBOM.</sub>
    </td>
  </tr>
</table>

## The admin console

Admins and maintainers run the server from inside Oleafly. The overview shows whether the server is healthy, who is online, how much storage it uses and the sign-ins of the last 30 days. Other pages cover people and their roles, access rules, projects, published notes, server settings, email, the security log and connection checks. The console shows titles, owners and sizes, and never opens a project.

<p align="center">
  <img src="https://cdn.oleafly.com/images/readme/0.5.0/server-admin.webp" alt="The Oleafly Server admin console showing the People page for a lab, with each member's role, devices and actions" width="100%" />
</p>

## Install

On a Linux machine with a domain name pointing at it:

```sh
curl -fsSL https://oleafly.com/server/install.sh | sudo sh
```

The installer:

1. Checks the machine: Linux on x86-64 or ARM, and ports 80 and 443 free.
2. Checks for Docker. If it is missing, it asks before installing it.
3. Downloads the newest release's files and checks each one against the release's `SHA256SUMS`.
4. Asks for your domain, a name for the server and how people sign in. It also offers to set up email and to keep files in an S3 bucket.
5. Shows a summary and asks before it changes anything. Then it writes its files to `/opt/oleafly-server`, with your settings in `.env` readable only by root. It never overwrites an existing `.env`.
6. Starts the server from the published image, with Caddy in front for HTTPS, waits until it answers, then prints the setup code and what to do next.

To finish, open Oleafly, choose **Add server**, enter your server's address and use the setup code to become its first admin.

If your institution doesn't allow piping a script into a shell, download `install.sh` and `SHA256SUMS` from the [latest release](https://github.com/Oleafly/oleafly-server/releases/latest), check the script with `sha256sum --check --ignore-missing SHA256SUMS`, read it and run it with `sudo sh install.sh`. Or use one of the other ways below.

## What you need

- A Linux machine that stays on. A small virtual machine is enough to start. Keep an eye on its memory and disk as your projects grow.
- A domain name, such as `collab.example.org`, with a DNS record pointing at the machine, and ports 80 and 443 open to it. If the machine has no public address, [use a tunnel](https://oleafly.com/docs/collaboration/server/#without-a-public-address).
- A way for people to sign in: a GitHub OAuth app, or your institution's sign-in (OpenID Connect). An email account the server can send from is optional. With it, the server can send invitations and notifications, and you can let people sign in with an emailed link.

## Other ways to run it

| Option | When to use it |
| --- | --- |
| Docker Compose by hand | Download `docker-compose.yml`, `Caddyfile`, `litestream.yml`, `env.example` and `SHA256SUMS` from the [latest release](https://github.com/Oleafly/oleafly-server/releases/latest) and check them. Rename `env.example` to `.env`, fill it in, then run `docker compose up -d`. |
| Coolify | You already run a Coolify server. |
| Unraid | You already run an Unraid server. The steps are [below](#unraid). |
| Render or Railway | You'd rather pay a hosting service than look after a machine. |
| Linux without Docker | A university machine where you can't use Docker. Each server release on the [Oleafly releases page](https://github.com/Oleafly/Oleafly/releases) includes a single Linux program for x86-64 and ARM. |

The [server guide](https://oleafly.com/docs/collaboration/server/) walks through the others.

Just want a look first? Open **Settings → Collaboration** in Oleafly and choose **Try it on this computer** before you add a server. It gives you a Docker command for a test server that only you can reach.

### Unraid

1. Set up HTTPS for a domain such as `collab.example.org` first, with a reverse proxy such as Nginx Proxy Manager or SWAG, or with a [Cloudflare Tunnel](https://oleafly.com/docs/collaboration/server/#without-a-public-address). Point it at port 8080 on your Unraid server.
2. Register a [sign-in provider](https://oleafly.com/docs/collaboration/server-access/#sign-in-providers), either a GitHub OAuth app or an OpenID Connect client. Its callback address is `https://collab.example.org/auth/callback/github` for GitHub and `https://collab.example.org/auth/callback/university` for OpenID Connect.
3. In the **Apps** tab, search for Oleafly Server and install it. Fill in **Public address** and the GitHub or OpenID Connect fields. The other settings are under **Show more settings**.
4. Once it runs, click its icon on the **Docker** tab, open **Logs** and find the newest line that starts with `Setup code:`. In Oleafly, open **Settings → Collaboration**, select **Add server** and enter the code to become the admin.

The template runs the server as Unraid's `nobody` user, so its data folder, `/mnt/user/appdata/oleafly-server`, belongs to the same user as the rest of your appdata. The **Docker** tab shows when a new release is out. Unraid doesn't make a backup before it updates the way the installer does, so back up that folder first.

## Update

Run the installer again with `update`:

```sh
curl -fsSL https://oleafly.com/server/install.sh | sudo sh -s -- update
```

It downloads the new release's files and image, keeps your `.env`, restarts the server and waits until it answers. When the version changes, it first copies your data to `/opt/oleafly-server/backups` and keeps the three newest copies. People connected at the time reconnect by themselves. It never moves a server to an older release.

To check on the server, run `sudo sh /opt/oleafly-server/install.sh status`. To remove it, run the same command with `uninstall`. Your data stays unless you type `delete` when it asks.

## Back up

Everything the server keeps lives in one data folder, or in that folder plus an S3 bucket if you store files in a bucket. [Storage, backups and limits](https://oleafly.com/docs/collaboration/server-operations/) covers backups, a restore drill and continuous copies with Litestream.

## What the server keeps and who can read it

The server keeps accounts, signed-in devices, a security log, server settings, published notes and every shared project with its full history, its comments and chat, and its newest compiled PDF. [What the server keeps](https://oleafly.com/docs/collaboration/server/#what-the-server-keeps) has the full list and how long each part stays.

Projects are not encrypted on the server. Anyone who can read the data folder, the machine's disk or your backups can read every project stored there. Inside Oleafly the rules are stricter: no server role, admin included, can open a project unless its owner added them. Every member's computer also keeps a full copy of each project shared with them.

[Sign-in and access](https://oleafly.com/docs/collaboration/server-access/) covers sign-in providers, access rules, guests and the admin console. The [security page](https://oleafly.com/security/) explains how the server protects sign-ins and changes.

## Get help

- Something went wrong while installing or updating: [open an install problem](https://github.com/Oleafly/oleafly-server/issues/new/choose).
- The server misbehaves once it runs: open a server bug, with the server version and what you saw.
- Not sure how to set something up: ask a question in the issues.

Please don't report security problems in public issues. Follow the [security policy](https://github.com/Oleafly/Oleafly/security/policy) instead.

## Source code

The server's source code lives in the [Oleafly repository](https://github.com/Oleafly/Oleafly), in `crates/oleafly-server`, next to the desktop app it works with. Releases built from it are published here.

## License

Oleafly Server is free software under the [GNU Affero General Public License v3.0](LICENSE).
