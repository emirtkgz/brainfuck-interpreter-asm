# Inputs
source_dir = ./src
files = $(wildcard $(source_dir)/*.asm)

# Objects
out_dir = ./out
objects = $(wildcard $(out_dir)/*.o)

# Output executable name
exe_name = test

make:
	$(foreach var,$(files),nasm -felf64 $(var) -g -i./src/ -o $(patsubst %.asm,%.o,$(subst $(source_dir),$(out_dir),$(var))) && ) echo "\n"
	gcc -no-pie -g -m64 $(objects) -o$(out_dir)/$(exe_name) 



	
