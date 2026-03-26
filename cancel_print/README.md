Run it with:

chmod +x /path/to/cancel_all_print_jobs.sh
/path/to/cancel_all_print_jobs.sh

If you want a one-liner instead:

lpstat -o | awk '{print $1}' | xargs -r cancel

If xargs -r does not work on your Mac, use this safer version:

jobs=$(lpstat -o | awk '{print $1}'); [[ -n "$jobs" ]] && echo "$jobs" | xargs cancel || echo "No print jobs found."

If you want to cancel all jobs for only one specific printer:

cancel -a "Your_Printer_Name"

To see printer names first:

lpstat -p -d