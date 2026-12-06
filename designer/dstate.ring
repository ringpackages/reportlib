/*
**	Project : Ring Report Designer
**	File    : designer/dstate.ring
**	Purpose : Designer state - the report template, selection, undo/redo, clipboard
**
**	The designer is one controller object built from layers (inheritance chain)
**		DesignerState -> DesignerCanvas -> DesignerProperties -> DesignerDialogs
**		-> ReportDesignerController (the window)
**	Each layer lives in its own file.
*/

# Application information
	C_APP_NAME	= "Ring Report Designer"
	C_APP_VERSION	= "1.0"

# Resize handles
	C_H_TL = 1
	C_H_T  = 2
	C_H_TR = 3
	C_H_R  = 4
	C_H_BR = 5
	C_H_B  = 6
	C_H_BL = 7
	C_H_L  = 8
	C_H_ROTATE = 9

# Mouse modes
	C_M_NONE      = 0
	C_M_MOVE      = 1
	C_M_RESIZE    = 2
	C_M_RUBBER    = 3
	C_M_CREATE    = 4
	C_M_BANDSIZE  = 5
	C_M_ROTATE    = 6

# Canvas layout (pixels)
	C_D_GUTTER  = 104
	C_D_PAD     = 28
	C_D_RULERH  = 24
	C_D_BANDGAP = 3

class DesignerState from WindowsControllerParent

	oTpl        = new ReportTemplate()
	oFonts      = new ReportFonts
	cFile       = ""
	aUndo       = []
	aRedo       = []
	nUndoLimit  = 100

	aSel        = []		# ids of the selected elements
	nBand       = 0		# selected band (when no element is selected)
	cTool       = "select"	# select text line shape image barcode
	nZoom       = 1.0
	nGrid       = 1		# grid size in mm
	lSnap       = true
	lShowGrid   = true
	aClip       = []		# copied elements
	nPasteCount = 0

	# Sample data used by the designer preview
	aSampleDS   = []		# data sets (hash tables, see rptMakeDataSet)
	cSampleFile = ""

	# Undo / Redo
	#--------------------------------------------------------------------------

	func pushUndo
		# Call before every change of the template
		aUndo + oTpl.snapshot()
		if len(aUndo) > nUndoLimit { del(aUndo, 1) }
		aRedo = []

	func canUndo
		return len(aUndo) > 0

	func canRedo
		return len(aRedo) > 0

	func undoAction
		if len(aUndo) = 0 { return }
		aRedo + oTpl.snapshot()
		oTpl.restoreSnapshot(aUndo[len(aUndo)])
		del(aUndo, len(aUndo))
		oTpl.lModified = true
		afterRestore()

	func redoAction
		if len(aRedo) = 0 { return }
		aUndo + oTpl.snapshot()
		oTpl.restoreSnapshot(aRedo[len(aRedo)])
		del(aRedo, len(aRedo))
		oTpl.lModified = true
		afterRestore()

	func afterRestore
		# Remove the selection of elements that no longer exist
		aKeep = []
		for nID in aSel {
			if oTpl.findElement(nID)[1] > 0 { aKeep + nID }
		}
		aSel = aKeep
		if nBand > oTpl.bandCount() { nBand = 0 }
		refreshAll()

	# Selection
	#--------------------------------------------------------------------------

	func isSelected nID
		return find(aSel, nID) > 0

	func selectOnly nID
		aSel = [ nID ]
		nBand = oTpl.elementBand(nID)

	func selectToggle nID
		nPos = find(aSel, nID)
		if nPos > 0 { del(aSel, nPos) else aSel + nID }

	func clearSelection
		aSel = []

	func selectAll
		aSel = []
		if nBand > 0 {
			aSel = oTpl.elementIDs(nBand)
		else
			aSel = oTpl.allElementIDs()
		}
		refreshAll()

	func activeBand
		# The band used when adding elements : selected element band, selected band or the detail band
		if len(aSel) > 0 { return oTpl.elementBand(aSel[1]) }
		if nBand > 0 { return nBand }
		nDetail = oTpl.findBand(C_BAND_DETAIL, 0)
		if nDetail > 0 { return nDetail }
		return 1

	func snapValue nValue
		if lSnap { return rptSnap(nValue, nGrid) }
		return rptRound(nValue, 2)

	# Clipboard
	#--------------------------------------------------------------------------

	func copyAction
		aClip = []
		for nID in aSel {
			aClip + oTpl.copyElement(nID)
		}
		nPasteCount = 0

	func cutAction
		copyAction()
		deleteAction()

	func pasteAction
		if len(aClip) = 0 { return }
		pushUndo()
		nTarget = activeBand()
		nPasteCount++
		aSel = []
		for aCopy in aClip {
			aNew = aCopy
			aNew[:x] = rptGet(aCopy, "x", 0) + 2 * nPasteCount
			aNew[:y] = rptGet(aCopy, "y", 0) + 2 * nPasteCount
			aNew[:name] = ""
			aSel + oTpl.pasteElement(nTarget, aNew)
		}
		refreshAll()

	func duplicateAction
		if len(aSel) = 0 { return }
		copyAction()
		pasteAction()

	func deleteAction
		if len(aSel) = 0 { return }
		pushUndo()
		for nID in aSel { oTpl.removeElement(nID) }
		aSel = []
		refreshAll()

	# Files
	#--------------------------------------------------------------------------

	func resetDocument
		cFile = ""
		aUndo = []
		aRedo = []
		aSel = []
		nBand = 0
		aSampleDS = []
		cSampleFile = ""

	func baseDir
		if cFile != "" { return rptFileDir(cFile) }
		return rptCurrentDir()

	func documentTitle
		cName = "Untitled"
		if cFile != "" { cName = rptFileName(cFile) }
		if oTpl.lModified { cName += " *" }
		return cName + " - " + C_APP_NAME
