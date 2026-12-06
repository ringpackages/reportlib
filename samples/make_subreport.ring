# Builds the sub-report sample : order_items.rrpt (the inner report) and orders_sub.rrpt (the outer one)
# Run from this folder :  ring make_subreport.ring
load "guilib.ring"
load "../reportlib/reportlib.ring"

new qApp {
	makeItems()
	makeOrders()
	see "Sub-report templates created." + nl
}

func makeItems
	oTpl = new ReportTemplate()
	oTpl.newDefaultReport()
	oTpl.setValue("title", "Order items")
	oTpl.aData[:params] + [ [ :name, "currency" ], [ :default, "USD" ] ]
	oTpl.removeBand(oTpl.findBand(C_BAND_REPORTHEADER, 0))
	nCH = oTpl.findBand(C_BAND_COLUMNHEADER, 0)
	oTpl.setBandHeight(nCH, 6)
	for aCol in [ [ "Product", 0, 70, "left" ], [ "Qty", 70, 15, "right" ], [ "Price", 85, 25, "right" ], [ "Amount", 110, 30, "right" ] ] {
		oTpl.addElementTo(nCH, C_EL_TEXT, [ [:x,aCol[2]],[:y,0],[:w,aCol[3]],[:h,6],[:text,aCol[1]],[:bold,1],[:align,aCol[4]],
			[:fill,"#455a64"],[:color,"#ffffff"],[:fontsize,8] ])
	}
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	oTpl.setBandHeight(nDet, 5.5)
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,0],[:w,70],[:h,5.5],[:text,"{product}"],[:fontsize,8] ])
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,70],[:y,0],[:w,15],[:h,5.5],[:text,"{qty}"],[:align,"right"],[:fontsize,8] ])
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,85],[:y,0],[:w,25],[:h,5.5],[:text,"{price}"],[:format,"#,##0.00"],[:align,"right"],[:fontsize,8] ])
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,110],[:y,0],[:w,30],[:h,5.5],[:text,"{qty * price}"],[:format,"#,##0.00"],[:align,"right"],[:fontsize,8],
		[:rules, [ [ [ "when", "qty * price >= 500" ], [ "set", "bold=1; color=#1b5e20" ] ] ] ] ])
	oTpl.addElementTo(nDet, C_EL_LINE, [ [:x,0],[:y,5.4],[:w,140],[:h,0],[:linecolor,"#cfd8dc"],[:linewidth,0.2] ])
	nRF = oTpl.addBand(C_BAND_REPORTFOOTER, 0, 7)
	oTpl.addElementTo(nRF, C_EL_TEXT, [ [:x,0],[:y,1],[:w,110],[:h,6],[:text,"Total ({@currency})"],[:bold,1],[:align,"right"],[:fontsize,8] ])
	oTpl.addElementTo(nRF, C_EL_TEXT, [ [:x,110],[:y,1],[:w,30],[:h,6],[:text,"{sum(qty * price)}"],[:format,"#,##0.00"],[:bold,1],[:align,"right"],[:fontsize,8],
		[:fill,"#eceff1"] ])
	oTpl.saveFile("order_items.rrpt")

func makeOrders
	oTpl = new ReportTemplate()
	oTpl.newDefaultReport()
	oTpl.setValue("title", "Orders with their items")
	oTpl.setValue("dataset", "orders")
	oTpl.aData[:params] + [ [ :name, "currency" ], [ :default, "USD" ] ]
	nRH = oTpl.findBand(C_BAND_REPORTHEADER, 0)
	oTpl.setElementProp(oTpl.elementIDs(nRH)[1], :text, "Orders with their items")
	nDet = oTpl.findBand(C_BAND_DETAIL, 0)
	oTpl.setBandHeight(nDet, 12)
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,0],[:y,1],[:w,100],[:h,7],[:text,"Order #{number}  -  {customer}"],[:bold,1],[:fontsize,11],[:fill,"#e3f2fd"],[:color,"#0d47a1"] ])
	oTpl.addElementTo(nDet, C_EL_TEXT, [ [:x,100],[:y,1],[:w,40],[:h,7],[:text,"{date}"],[:align,"right"],[:color,"#607d8b"],[:fill,"#e3f2fd"] ])
	oTpl.addElementTo(nDet, C_EL_SUBREPORT, [ [:x,10],[:y,9],[:w,140],[:h,10],[:file,"order_items.rrpt"],[:source,"items"],[:params,"currency=@currency"] ])
	oTpl.saveFile("orders_sub.rrpt")
