Project : A secure file sharing tool 

Overview: this is a simple command line tool which was build to share sensitive files which contain documents for a investigation on human rights

tools integrated:
- ed25519 SSH keys (for secure authentication)
- age (for encrypting the files)
- scp (for transferring files over the network)
- sha256sum (to verify the file's integrity)

How to set up?

+ before using this tool you will first need to generate your secure keys.
	use "./setup_keys.sh" 
	this will create two files in your system hr_investigation_key and hr_investigration_key.pub
	the file with the ".pub" at the end is your public key, give this to anyone wants to share files with you

+ how to send a file?
in order to send a file youll need 3 things
--> the file you want to send
--> the recievers public key
--> the recievers machine address

example : ./send.sh notes.txt bob_key.pub bob@192.168.1.10:~/Documents/
here notes.txt would be the file that you want to send bob_key.pub is the public key of the person you want to send it to and bob@192.168.1.10:~/Documents/ is that persons machine along with a path

when you use the command above it will also generate a log which you can check to keep track of files sent along with timeline


+ how to recive a file?
When someone sends you a file, you will receive an encrypted ".age" file and a ".sha256" checksum file. You use your private key to unlock it.

Command format:
./receive.sh <encrypted_file.age> <private_key_path>

Example:
./receive.sh notes.txt.age ~/.ssh/hr_investigation_key


