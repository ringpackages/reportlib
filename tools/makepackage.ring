# Builds package/reportlib.zip : the files of the package with the paths they have inside the Ring folder.
#
# The project is laid out like the Ring folder (libraries/, samples/, tools/, bin/), so the zip keeps the paths of the repository :
#	libraries/reportlib/		the report engine
#	samples/UsingReportLib/		the samples
#	tools/reportdesigner/		the designer and its tests
#	bin/load/reportlib.ring		the loader : load "reportlib.ring"
# and the documentation (docs/) goes to tools/reportdesigner/docs/.
# RingPM copies this one zip into ring/package (one file instead of hundreds) and setup.ring extracts it into the Ring folder.
# Run it again whenever the library, the designer, the samples or the documentation change :
#     ring tools/makepackage.ring
#
# The files are the ones that git knows (tracked, or new and not ignored), and still exist on the disk.
load "ziplib.ring"

C_PREFIXES = [ "libraries/", "samples/", "tools/", "bin/" ]   # the folders that keep their paths
C_DOCS = "docs/"                                              # goes to tools/reportdesigner/docs/
C_DOCSTARGET = "tools/reportdesigner/docs/"

func main

	# the root of the project : the folder above this program
	cProgram = substr(sysargv[2], "\", "/")
	nSlash = 0
	nProgramLen = len(cProgram)
	for nChar = 1 to nProgramLen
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
	if not direxists("package")
		systemSilent("mkdir package")
	ok
	cTarget = "package/reportlib.zip"
	if fexists(cTarget)
		remove(cTarget)
	ok
	oZip = zip_openfile(cTarget, "w")
	# the folders first : the extractor of RingZip needs them
	aNames = []
	for cFile in aFiles
		aNames + zipName(cFile)
	next
	for cFolder in folderList(aNames)
		zip_entry_open(oZip, cFolder)
		zip_entry_close(oZip)
	next
	nFileCount = len(aFiles)
	for nFile = 1 to nFileCount
		zip_entry_open(oZip, aNames[nFile])
		zip_entry_fwrite(oZip, aFiles[nFile])
		zip_entry_close(oZip)
	next
	zip_close(oZip)
	nBytes = len(read(cTarget))
	? "" + len(aFiles) + " files, " + (floor(nBytes / 104857.6 + 0.5) / 10) + " MB -> " + currentdir() + "/" + cTarget

# The name of a file inside the zip
func zipName cFile
	if left(cFile, len(C_DOCS)) = C_DOCS
		return C_DOCSTARGET + right(cFile, len(cFile) - len(C_DOCS))
	ok
	return cFile

# The files of the package : what git tracks, without the package files, the generated files and the test outputs
func packageFiles

	cOutput = tempFolder() + "/reportlib_makepackage_files.txt"
	system("git -c core.quotepath=off ls-files --cached --others --exclude-standard > " + cOutput)
	aLines = str2list(read(cOutput))
	remove(cOutput)
	aFiles = []
	for cLine in aLines
		cLine = trim(cLine)
		if cLine = "" or not fexists(cLine) { loop }
		if cLine = "tools/makepackage.ring" { loop }
		if left(cLine, 18) = "docs/.ringdoc-cache" { loop }
		if left(cLine, 6) = "tests/" or substr(cLine, "/tests/") > 0
			if right(cLine, 5) != ".ring" { loop }
		ok
		if right(cLine, 4) = ".pdf" or right(cLine, 4) = ".csv" { loop }
		lKeep = ( left(cLine, len(C_DOCS)) = C_DOCS )
		for cPrefix in C_PREFIXES
			if left(cLine, len(cPrefix)) = cPrefix { lKeep = true }
		next
		if not lKeep { loop }
		aFiles + cLine
	next
	return sort(aFiles)

# Every folder that holds a file, with the folders above it : "a/b/c.txt" gives "a/" and "a/b/", sorted
func folderList aFiles

	aSeen = []
	aFolders = []
	for cFile in aFiles
		nFileLen = len(cFile)
		for nChar = 1 to nFileLen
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
