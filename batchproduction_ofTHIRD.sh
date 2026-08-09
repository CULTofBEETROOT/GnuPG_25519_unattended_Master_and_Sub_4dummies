#!/bin/bash

## Function to process input files
process_files() {
    ownername_file=$1
    mlddrss_file=$2

rm -rf /home/$USER/Downloads/runEmails;
rm -rf /home/$USER/Downloads/batchgpgtmp;
    # Check if both files exist
    if [[ ! -f "$ownername_file" ]] || [[ ! -f "$mlddrss_file" ]]; then
        echo "Both input files must exist."
        exit 1
    fi

    # Read each line from both files and process them
    paste "$mlddrss_file" | while IFS=$'\t' read -r mlddrss; do
        # Ensure both values are non-empty
        if [[ -z "$mlddrss" ]]; then
            echo "Skipping invalid entry ($mlddrss_file -> $mlddrss is empty)."
            continue
        fi

        # Create a script for the current ownername
	mkdir -p /home/$USER/Downloads/batchgpgtmp
	mlddrssT=$(echo "$mlddrss" | sed 's/@.*//');
        sed "s/someUserRealName/${ownername}/" /home/$USER/Downloads/THIRD.sh > /home/$USER/Downloads/batchgpgtmp/$mlddrssT.sh
        
        # Update the file with user-specific gnupg path
        sed -i "s/\$USER_HOME\/.gnupg/\$USER_HOME\/.gnupg$mlddrssT/" /home/$USER/Downloads/batchgpgtmp/$mlddrssT.sh
        
        # Set the permissions for the script
        chmod 777 /home/$USER/Downloads/batchgpgtmp/"$mlddrssT.sh"

        # Update the email in the file
        sed -i "s/some.body@example.com/${mlddrss}/" /home/$USER/Downloads/batchgpgtmp/$mlddrssT.sh

        # Set the permissions for the new email-linked script
        chmod 777 /home/$USER/Downloads/batchgpgtmp/"$mlddrssT.sh"
        
        # Export Keys locally
        mkdir -p /home/$USER/Downloads/myKeys;
        chmod -R 777 /home/$USER/Downloads/myKeys;
        mkdir -p /home/$USER/Downloads/runEmails;
        chmod -R 777 /home/$USER/Downloads/runEmails;
        sed -i 's/exit 1/One/' /home/$USER/Downloads/batchgpgtmp/"$mlddrssT.sh" 
        sed 's/exit//' /home/$USER/Downloads/batchgpgtmp/"$mlddrssT.sh" > /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
	# Remove the temporary file
        rm /home/$USER/Downloads/batchgpgtmp/$mlddrssT.sh;
		sed -i 's/One/exit 1/' /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
        echo "gpg --homedir \"/mnt/usb_gpg/.gnupg$mlddrssT\" --export --armor \"$mlddrss\" > \"/home/$USER/Downloads/myKeys/${mlddrssT}_public.asc\"" >>  /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
        echo "gpg --homedir \"/mnt/usb_gpg/.gnupg$mlddrssT\" --export-secret-keys --armor \"$mlddrss\" > \"/home/$USER/Downloads/myKeys/${mlddrssT}_secret.asc\"" >>  /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
		echo "cat \"/home/$USER/Downloads/myKeys/${mlddrssT}_public.asc\" | curl -T - https://keys.openpgp.org" >>  /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
        echo "exit" >> /home/$USER/Downloads/runEmails/"$mlddrssT.sh"
        echo "Processed owner: $ownername, email: $mlddrss"
        echo "use your keys from /home/$USER/Downloads/myKeys and eventually delete this directory!"


    done

    chmod 777 /home/$USER/Downloads/runEmails/*.sh;

    for f in /home/$USER/Downloads/runEmails/*.sh; do 
		"$f" ; 
    done
	gpg --import /home/$USER/Downloads/myKeys/*.asc
    mv /root/gpg/.gnupg* /mnt/usb_gpg/
}

# Call the function with the two input files
process_files "$1" "$2"
