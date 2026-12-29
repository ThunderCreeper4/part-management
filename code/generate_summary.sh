#!/bin/bash

# Variables
readonly PRINTERIP=127.0.0.1
readonly PRINTERPORT=9100

# Calculate hash before initiating operations that would change it
OLDHASH=$(sha1sum /data/Service/Parts\ Needed/summary.txt | awk '{print $1}')
BLANKHASH=$(echo "No valid parts detected\n" | sha1sum | awk '{print $1}')

# Check if there are any CSVs in the Parts directory
test-for-parts(){
	for i in /data/Service/Parts\ Needed/parts/*.csv; do
		if [ -f "$i" ]; then
			return 0
		fi
	done
	return 1
}

# Test for changes
updated-parts(){
	NEWHASH=$(sha1sum /data/Service/Parts\ Needed/summary.txt | awk '{print $1}')
	if [[ "$OLDHASH" == "$NEWHASH" ]]; then
		return 1
	elif [[ "$OLDHASH" == "$BLANKHASH" ]]; then
		return 1
	else
		return 0
	fi
}

# Main loop
# Use test-for-parts to test for valid csv files,
# Then execute text processing on the csvs.
# Output is stored in a user readable summary.txt file
if test-for-parts; then
	echo -e "These parts are currently needed. To remove parts from this list, access the MOS\nServer and remove the corresponding CSV file from Service/Parts Needed/parts" > /data/Service/Parts\ Needed/summary.txt
	for i in /data/Service/Parts\ Needed/parts/*.csv; do
		echo -e "\n\n$(basename "$i") \n\n$(awk -F ";" -f /data/Service/Parts\ Needed/code/text_processing.awk "$i")" >> /data/Service/Parts\ Needed/summary.txt
	done
else
	echo "No valid parts detected" > /data/Service/Parts\ Needed/summary.txt
fi

# Use updated-parts to test for changes
# Should changes occur the result is compared to a blank
# result (e.g. no csvs in the target directory)
# Should there be new valid parts the list is printed
if updated-parts; then
	nc $PRINTERIP $PRINTERPORT -q 0 < /data/Service/Parts\ Needed/summary.txt
fi
