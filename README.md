Decompiling KSP script. This does not add KSPBuildtools or any other mod. It expects a unixenviroment but you may
find luck in using wsl if you are a windows user. It was inspired by https://gist.github.com/HB-Stratos/af9250029a93eec67b37ec9bd8a1009d and as he mentiond

## THIS IS AGAINST THE [Take2 EULA](https://www.take2games.com/legal/en-US/)
Yes you herd it correctly you can read more about it in the gist linked above, fyi.

Usage instructions:
decompile ksp
```bash
./kspdecompscript.sh /path/to/ksp/install
```
It needs to be the windows ksp version 1.12.5 (has better modding support + performance then the linux native build).

This does the following:
* Decompile the dll into the project directory myproj
* Builds a new Assembly-CSharp.dll and Assembly-CSharp.pdb file for ksp
* symlinks this .pdb and .dll to ksp copy inside this repo directory.

You should now be able to start this ksp-version with wine or proton and wolla.
