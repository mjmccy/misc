System Settings → Printers & Scanners → at the bottom, change Default Printer.

If the printer is not listed yet:

Open System Settings.
Go to Printers & Scanners.
Click Add Printer, Scanner, or Fax…
Add your printer.
Then set it in Default Printer.

From Terminal, you can also see the current default printer with:

lpstat -d

And list available printers with:

lpstat -p

If you want to set it from Terminal, use:

sudo lpadmin -d "Exact_Printer_Name"

Example:

sudo lpadmin -d "HP LaserJet Pro M404"

To get the exact printer name first:

lpstat -p -d