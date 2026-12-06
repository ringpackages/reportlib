# Builds extensions/reportdesigner.zip : the files of the package with the paths they have inside the Ring folder.
#
# RingPM copies this one zip into ring/extensions (one file instead of hundreds) and setup.ring extracts it into
# the Ring folder :  the project goes to ring/tools/reportdesigner/ and the loader to ring/bin/load/reportlib.ring.
# Run it again whenever the library, the designer, the samples or the documentation change :
#     ring tools/makepackage.ring
#
# The files are the ones that git tracks (git ls-files), and still exist on the disk.
load "ziplib.ring"

C_TARGETFOLDER = "tools/reportdesigner/"                   # the folder of the project inside the Ring folder
C_LOADER = "bin/load/reportlib.ring"                       # load "reportlib.ring" works from any program
C_LOADERTEXT = 'load "../../tools/reportdesigner/reportlib/reportlib.ring"'
C_MANIFEST = C_TARGETFOLDER + "package-files.txt"          # the list of the files

func main

	# the root of the project : the folder above this program
	cProgram = substr(sysargv[2], "\", "/")
	nSlash = 0
	for nChar = 1 to len(cProgram)
		if cProgram[nChar] = "/" { nSlash = nChar }
	next
	if nSlash > 0
		chdir(left(cProgram, nSlash - 1) + "/..")
	else
		chdir("..")
	ok
	aFiles = packageFiles()
	if len(aFiles) = 0
		? "No files : run this program inside the git repository of the project"
		return
	ok
	cList = ""
	for cFile in aFiles
		cList += C_TARGETFOLDER + cFile + nl
	next
	cList += C_LOADER + nl + C_MANIFEST + nl
	if not direxists("extensions")
		systemSilent("mkdir extensions")
	ok
	cTarget = "extensions/reportdesigner.zip"
	if fexists(cTarget)
		remove(cTarget)
	ok
	oZip = zip_openfile(cTarget, "w")
	# the folders first : the extractor of RingZip needs them
	for cFolder in folderList(aFiles)
		zip_entry_open(oZip, C_TARGETFOLDER + cFolder)
		zip_entry_close(oZip)
	next
	zip_entry_open(oZip, "bin/")
	zip_entry_close(oZip)
	zip_entry_open(oZip, "bin/load/")
	zip_entry_close(oZip)
	for cFile in aFiles
		zip_entry_open(oZip, C_TARGETFOLDER + cFile)
		zip_entry_fwrite(oZip, cFile)
		zip_entry_close(oZip)
	next
	zip_entry_open(oZip, C_LOADER)
	zip_entry_write(oZip, C_LOADERTEXT, len(C_LOADERTEXT))
	zip_entry_close(oZip)
	zip_entry_open(oZip, C_MANIFEST)
	zip_entry_write(oZip, cList, len(cList))
	zip_entry_close(oZip)
	zip_close(oZip)
	nBytes = len(read(cTarget))
	? "" + (len(aFiles) + 2) + " files, " + (floor(nBytes / 104857.6 + 0.5) / 10) + " MB -> " + currentdir() + "/" + cTarget

# The files of the package : what git tracks, without the package files, the generated files and the test outputs
func packageFiles

	cOutput = tempFolder() + "/reportdesigner_makepackage_files.txt"
	system("git -c core.quotepath=off ls-files > " + cOutput)
	aLines = str2list(read(cOutput))
	remove(cOutput)
	aFiles = []
	for cLine in aLines
		cLine = trim(cLine)
		if cLine = "" or not fexists(cLine) { loop }
		if find(["package.ring", "main.ring", "setup.ring", "uninstall.ring", "tools/makepackage.ring"], cLine) > 0 { loop }
		if left(cLine, 11) = "extensions/" or left(cLine, 18) = "docs/.ringdoc-cache" { loop }
		if left(cLine, 6) = "tests/" and right(cLine, 5) != ".ring" { loop }
		if right(cLine, 4) = ".pdf" or right(cLine, 4) = ".csv" { loop }
		aFiles + cLine
	next
	return sort(aFiles)

# Every folder that holds a file, with the folders above it : "a/b/c.txt" gives "a/" and "a/b/", sorted
func folderList aFiles

	aSeen = []
	aFolders = []
	for cFile in aFiles
		for nChar = 1 to len(cFile)
			if cFile[nChar] = "/"
				cFolder = left(cFile, nChar)
				if find(aSeen, cFolder) = 0
					aSeen + cFolder
					aFolders + cFolder
				ok
			ok
		next
	next
	return sort(aFolders)

func tempFolder

	cFolder = sysget("TEMP")
	if cFolder = "" { cFolder = sysget("TMPDIR") }
	if cFolder = "" { cFolder = "/tmp" }
	return substr(cFolder, "\", "/")

func systemSilent cCmd
	if isWindows()
		system(cCmd + " >nul 2>nul")
	else
		system(cCmd + " > /dev/null")
	ok
