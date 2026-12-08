# tmux-loadavg

Tmux plugin that displays the system's one-minute load average on Linux and macOS.

## Usage

Add `#{cpu_loadavg}` to the tmux `status-right` option before loading the plugin.

```
set -g status-right "[#{cpu_loadavg}]"
```

The plugin displays `N/A` if the load average is unavailable or the OS is unsupported.

### Installation with [Tmux Plugin Manager](https://github.com/tmux-plugins/tpm) (recommended)

Add plugin to the list of TPM plugins in `.tmux.conf`:

    set -g @plugin 'chocoby/tmux-loadavg'

Hit `prefix + I` to fetch the plugin and source it.

If format strings are added to `status-right`, they should now be visible.

### Manual Installation

Clone the repo:

    $ git clone https://github.com/chocoby/tmux-loadavg ~/clone/path

Add this line to the bottom of `.tmux.conf`:

    run-shell ~/clone/path/loadavg.tmux

Reload TMUX environment (type this in terminal)

    $ tmux source-file ~/.tmux.conf

If format strings are added to `status-right`, they should now be visible.

## Tests

With Bash and tmux installed, run `bash tests/loadavg.sh` on Linux or macOS.

## Special Credit

This plugin is roughly based on the various plugins in [tmux-plugins](https://github.com/tmux-plugins).

### License

[MIT](MIT-LICENSE)
