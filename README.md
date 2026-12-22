# freshrss.org

Content files for [freshrss.org](http://freshrss.org) website.

This repository contains content (in HTML and Markdown), configuration,
templates and a Makefile to help to build the website.

Some old blog posts are written in Markdown under the `articles/` directory.

freshrss.org uses [boop!](https://framagit.org/marienfressinaud/boop) a simple
static site generator.

This documentation is intended to people who wants to contribute to the code of
[freshrss.org](https://freshrss.org). If you’re looking for more generic
instructions on how to contribute to FreshRSS, please [take a look at our
dedicated document](https://github.com/FreshRSS/FreshRSS/blob/edge/CONTRIBUTING.md#how-to-contribute-to-freshrss).

## Get started

First, follow the instructions [to install boop!](https://framagit.org/marienfressinaud/boop#installation).
It is pretty straightforward and it has very few dependencies.

Generate the website under a `_site/` directory with:

```console
$ make build
```

You can then open the `_site/index.html` file in a browser, or execute this
command:

```console
$ make open
```

The built pages and articles are cached under a `_cache/` directory. It is
possible to clean the building environment with:

```console
$ make clean
```

To get a glimpse of the existing source files, execute:

```console
$ make tree
```

## Deployment

The website is published by [a GitHub workflow](.github/workflows/deploy.yml) at each push to `main`.
It is built in a job without access to any secret, and copied to the server with `rsync` in another one.

The second job uses these secrets, which must be set in the environment `production` of the repository (limited to the branch `main`),
not as repository secrets, as those can be read from any branch:

- `SSH_PRIVATE_KEY`: a key used only for this
- `SSH_KNOWN_HOSTS`: the public keys of the server, as given by `ssh-keyscan -p <port> freshrss.org`,
  after comparing them with `/etc/ssh/ssh_host_*_key.pub` on the server
- `SSH_PORT`
- `SERVER_DEST`: `user@freshrss.org:/website/`

On the server, restrict the key in `~/.ssh/authorized_keys` to the parent directory of the website, which must contain nothing else.
The path in `SERVER_DEST` is then relative to that parent (here, the website is in its subdirectory `website/`):

```text
restrict,command="rrsync -wo -munge /path/to/parent" ssh-ed25519 AAAA…
```

The key can then only write in that directory (`-wo`), and symbolic links are disabled (`-munge`), as the web server could follow them to other files.

Never use `/` as the path in `SERVER_DEST`: without this restriction, it is the root of the server, and `rsync --delete` removes everything it can there.
