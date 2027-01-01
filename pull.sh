source ./env.txt

source_string=$(grep -m 1 "source=" "$workspaces_dir/$1/$config_file")
source=$(echo ${source_string/source=})

git clone $source "$workspaces_dir/$1/$source_dir"