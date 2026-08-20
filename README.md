# My dotfiles

I'm using CLI called chezmoi to simplify my life!
Using `chezmoi add <path to dotfile>` your files add in git repository.
With command `chezmoi edit <path to file>` your cant edit file, but if you
edit original file: `nvim ~/.zshrc` for the changes chezmoi's repository is
necessary called command: `chezmoi add <path to file updated>`

The chezmoi using git diff for send just changes files! so if you've edit
a file in `~/.config/i3/config` just a changes file added to chezmoi's repository.

## Pull my dotfiles to my new PC

Now, how to send my dotfiles in remote repository to my PC? just install  chezme and run command:
`chezmoi init --aply <url-your-repository-dotfiles>` automation your files
loading.
