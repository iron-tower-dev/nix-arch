# Temporary Environments

Sometimes you want to use a tool without permanently installing it. Nix lets you spin up a shell with any package available, then throws it all away when you exit.

No changes to your profile. No leftover files. Just a quick environment that disappears.

## nix shell — try a package instantly

The `nix shell` command drops you into a new shell with a package available:

```bash
nix shell nixpkgs#ripgrep
```

Now `rg` is in your PATH. Try it:

```bash
$ rg --version
ripgrep 14.1.0
```

Type `exit` or press `Ctrl+D` to leave. The package is gone — it's no longer in your PATH.

```bash
$ exit
$ rg --version
bash: rg: command not found
```

## Combining multiple packages

You can list several packages in one command. They all become available together:

```bash
nix shell nixpkgs#python3 nixpkgs#nodejs nixpkgs#ripgrep
```

Inside this shell, you have Python, Node.js, and ripgrep all at once:

```bash
$ python3 --version
Python 3.12.4

$ node --version
v20.15.0

$ rg --version
ripgrep 14.1.0
```

Exit the shell and they're all gone.

## Legacy syntax: nix-shell -p

The older command `nix-shell -p` does the same thing with slightly different syntax:

```bash
nix-shell -p python3 nodejs ripgrep
```

Notice: no `nixpkgs#` prefix needed. Package names are bare.

**When to use which:**

| Command | When to use |
|---------|-------------|
| `nix shell nixpkgs#pkg` | Default choice. Works with flakes enabled. |
| `nix-shell -p pkg` | Quick one-offs. Shorter to type. Works without flakes. |

Both create the same kind of temporary environment. Use whichever feels more natural.

## Environments are discarded on exit

This is the key point: temporary environments don't touch your system.

- Nothing is added to your Nix profile
- No symlinks are created in `~/.nix-profile`
- `nix profile list` won't show these packages
- When you exit the shell, the packages are simply no longer available

The package data stays in `/nix/store` temporarily (until garbage collection), but it's not linked anywhere you'd use it.

## Use cases

### Testing a tool before committing

Want to see if `bat` (a `cat` replacement) is worth installing?

```bash
$ nix shell nixpkgs#bat
$ bat ~/.bashrc
```

If you like it, install it permanently with `nix profile install nixpkgs#bat`. If not, just exit.

### Running a script with specific dependencies

You have a Python script that needs `requests`, but you don't want to install Python globally:

```bash
nix shell nixpkgs#python3 nixpkgs#python3Packages.requests
```

```bash
$ python3 -c "import requests; print(requests.get('https://httpbin.org/ip').json())"
{'origin': '203.0.113.42'}
```

### Comparing package versions

Need to check behavior across different versions? Open two terminals:

```bash
# Terminal 1
nix shell nixpkgs#nodejs_18

# Terminal 2
nix shell nixpkgs#nodejs_20
```

Each shell has a different Node.js version. Compare behavior side by side.

## Try it

1. Run `nix shell nixpkgs#cowsay` and then run `cowsay "hello from nix"`
2. Exit the shell and confirm `cowsay` is no longer available
3. Try combining packages: `nix shell nixpkgs#figlet nixpkgs#lolcat` then run `figlet "Nix" | lolcat`

## What's next

Temporary environments are great for one-off tasks. But what if you want a reproducible, shareable project environment? That's where flakes come in — see [04-flakes-basics.md](04-flakes-basics.md).
