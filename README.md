This is how i managage my config files on different machines, my git repo is the single source of truth, with the workflow below im able to make changes to files and update the repo. 

## First Step
clone as bare repo

```bash
git clone --bare git@github.com:clevermrj/dot-rice.git $HOME/.dotfiles
```


## Second Step 
lets create an alias to link the git database (~/.dotfiles) and the work tree (where the files are e.g. ~/.bashrc, ~/.config/nvim ..etc)...NO symlinks!! 
Type the command below for a temporary alias. 
```bash
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
```


## Third Step 
write dot files to $HOME/ 
```bash 
dot checkout -f #the -f flag will overrite existing files, back up files you dont want to lose. 
``` 

## 4. One-time config

```bash
dot config status.showUntrackedFiles no
dot config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
dot fetch
dot branch --set-upstream-to=origin/main main
source ~/.bashrc   # the alias is permanent from here on
```

### Example workflow

```bash
nvim ~/.config/rofi #makes some change  
dot status                      # what changed
dot add .config/rofi/config.rasi   # stage a file (always name it)
dot commit -m "tweak rofi"
dot push
dot pull                        # get changes from another machine
dot ls-files                    # list everything tracked
```



