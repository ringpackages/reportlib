# Sample data shared by the sample apps

func sampleOrders
	aOrders = [
		[ [:number, 1001], [:customer, "Delta Trading"], [:date, "2026-03-04"], [:items, [
			[ [:product, "Keyboard"], [:qty, 5], [:price, 24.5] ],
			[ [:product, "Monitor 24 inch"], [:qty, 2], [:price, 139.9] ] ] ] ],
		[ [:number, 1002], [:customer, "Nile Software"], [:date, "2026-03-09"], [:items, [
			[ [:product, "Laptop"], [:qty, 3], [:price, 899] ],
			[ [:product, "Docking station"], [:qty, 3], [:price, 79.95] ],
			[ [:product, "USB cable"], [:qty, 10], [:price, 3.2] ] ] ] ],
		[ [:number, 1003], [:customer, "Pyramid Foods"], [:date, "2026-03-15"], [:items, [
			[ [:product, "Label printer"], [:qty, 1], [:price, 210] ] ] ] ]
	]
	return aOrders
