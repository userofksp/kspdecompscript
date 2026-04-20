set -e

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 ksp-path"
    exit 1
fi
ksppath="$(realpath $1)"

#copy ksp
if [ ! -d "ksp" ]; then
    cp -r $1/. ksp
fi


#Deobjuscate dll
if [ ! -f "$ksppath/KSP_x64_Data/Managed/Assembly-CSharp-cleaned.dll" ]; then
   #Assembly-CSharp-cleaned.dll - create
   if [ ! -d "newproj" ]; then
      #de4dot - build
      git clone https://github.com/de4dot/de4dot
      (
      cd de4dot/
      msbuild -v:m -restore -t:Build -p:Configuration=Release -p:TargetFramework=net45 de4dot.netframework.sln
      )
      fi
   mono ./de4dot/Release/net45/de4dot.exe --dont-rename ksp/KSP_x64_Data/Managed/Assembly-CSharp.dll
fi

#Extract dll
if [ ! -d "myproj" ]; then
   #myproj - create
   if ! dotnet tool list --local | grep -q "ilspycmd        9.1.0.7988"; then
        echo "You need to install ilspy. Run"
        echo "dotnet tool install --local ilspycmd --version 9.1.0.7988 --allow-downgrade"
        exit 1
   fi
   mkdir myproj
   (
   ksppath="$(realpath ./ksp)"
   cd myproj
   dotnet ilspycmd $ksppath/KSP_x64_Data/Managed/Assembly-CSharp-cleaned.dll -p -lv CSharp7_3 -o . ||{
   echo "ilspycmd failed"
   cd ..
   rm myproj
   }
   )
fi

#manualy patch the code
quilt push -a || true


#Create new dll or pdb
if [ ! -f "myproj/bin/Release/net45/Assembly-CSharp.dll" ] || [ ! -f "myproj/bin/Release/net45/Assembly-CSharp.pdb" ]; then
    (
    cd myproj
    dotnet build -c Release /p:DebugType=full /p:DebugSymbols=true
    )
fi

#Symlink stuff
(
cd ksp/KSP_x64_Data/Managed/
if [ ! -L "Assembly-CSharp.dll" ]; then
  #rm Assembly-CSharp.dll
  ln -sf  ../../../myproj/bin/Release/net45/Assembly-CSharp.dll Assembly-CSharp.dll
fi
if [ ! -L "ksp/KSP_x64_Data/Assembly-CSharp.pdb" ]; then
  ln -s ../../../myproj/bin/Release/net45/Assembly-CSharp.pdb Assembly-CSharp.pdb
fi
)
