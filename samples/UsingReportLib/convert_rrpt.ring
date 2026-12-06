# Converts report files (.rrpt) to the Ring list format. JSON files of the older versions are read too.
# Run from the folder of the files :  ring convert_rrpt.ring file1.rrpt file2.rrpt ...
load "guilib.ring"
load "reportlib.ring"

nLenSysargv = len(sysargv)
for i = 3 to nLenSysargv {
	oTpl = new ReportTemplate()
	if oTpl.loadFile(sysargv[i]) and oTpl.saveFile(sysargv[i]) {
		see sysargv[i] + " : converted" + nl
	else
		see sysargv[i] + " : " + rptLastError() + nl
	}
}
