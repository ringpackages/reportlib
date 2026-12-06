# Sample data shared by the sample apps

func sampleOrders
	aOrders = [
		[ :number = 1001, :customer = "Delta Trading", :date = "2026-03-04", :items = [
			[ :product = "Keyboard", :qty = 5, :price = 24.5 ],
			[ :product = "Monitor 24 inch", :qty = 2, :price = 139.9 ] ] ],
		[ :number = 1002, :customer = "Nile Software", :date = "2026-03-09", :items = [
			[ :product = "Laptop", :qty = 3, :price = 899 ],
			[ :product = "Docking station", :qty = 3, :price = 79.95 ],
			[ :product = "USB cable", :qty = 10, :price = 3.2 ] ] ],
		[ :number = 1003, :customer = "Pyramid Foods", :date = "2026-03-15", :items = [
			[ :product = "Label printer", :qty = 1, :price = 210 ] ] ]
	]
	return aOrders

# Invoice lines : list of hash tables
func sampleInvoiceItems
	return [
		[ :product = "Ring Report Designer License", :note = "Team license, 5 developers, 1 year", :qty = 5, :price = 149.00 ],
		[ :product = "RingQt Training Workshop", :note = "Two-day on-site workshop", :qty = 2, :price = 1200.00 ],
		[ :product = "Custom Report Templates", :note = "Design and delivery of 6 templates", :qty = 6, :price = 320.00 ],
		[ :product = "Priority Support Plan", :note = "12 months, 24h response time", :qty = 1, :price = 890.00 ],
		[ :product = "Data Import Connector", :note = "CSV / JSON / SQLite import module", :qty = 1, :price = 450.00 ],
		[ :product = "Barcode Label Pack", :note = "Code39 and EAN-13 label layouts", :qty = 3, :price = 75.50 ],
		[ :product = "PDF Archive Service", :note = "Monthly report archive, 3 months", :qty = 3, :price = 39.90 ]
	]

# Products : list of hash tables (image = file path)
func sampleProducts
	return [
		[ :name = "AeroBook 14", :category = "Computers", :description = "Ultra-light 14 inch laptop with all-day battery, 16 GB memory and a bright matte display.", :price = 1249, :stock = 34, :rating = 4.6, :image = "images/product1.png" ],
		[ :name = "NovaPhone X", :category = "Mobile", :description = "6.5 inch OLED smartphone, 5G, triple camera system and fast wireless charging.", :price = 899, :stock = 8, :rating = 4.4, :image = "images/product2.png" ],
		[ :name = "StudioBeat Pro", :category = "Audio", :description = "Over-ear wireless headphones with adaptive noise cancelling and 40 hours of playback.", :price = 249.9, :stock = 120, :rating = 4.8, :image = "images/product3.png" ],
		[ :name = "PulseWatch S3", :category = "Mobile", :description = "Fitness smartwatch with GPS, heart-rate tracking and a two week battery life.", :price = 199, :stock = 56, :rating = 4.1, :image = "images/product4.png" ],
		[ :name = "LensMaster R7", :category = "Computers", :description = "Mirrorless 24 MP camera with 4K video, in-body stabilisation and dual card slots.", :price = 1599, :stock = 6, :rating = 4.7, :image = "images/product5.png" ],
		[ :name = "BassCube Mini", :category = "Audio", :description = "Portable bluetooth speaker, waterproof, 360 degree sound and a 12 hour battery.", :price = 79.5, :stock = 210, :rating = 3.9, :image = "images/product6.png" ]
	]

# Staff : list of hash tables
func sampleStaff
	aNames = [ "Amira Hassan", "Omar Farouk", "Layla Mansour", "Karim Nabil", "Sara Adel", "Youssef Tarek",
		   "Nour El-Din", "Hana Samir", "Mostafa Ali", "Dina Fathy", "Tamer Wagdy", "Rania Shaker" ]
	aPositions = [ "Sales Manager", "Support Engineer", "Senior Developer", "Financial Analyst", "UX Designer", "QA Lead" ]
	aDeps = [ "Sales", "Support", "Development", "Finance" ]
	aRows = []
	nLenNames = len(aNames)
	for i = 1 to nLenNames {
		cMail = lower(substr(aNames[i], " ", ".")) + "@ringsystems.example"
		aRows + [ :name = aNames[i], :position = aPositions[i % 6 + 1], :department = aDeps[i % 4 + 1],
			  :email = cMail, :phone = "+20 10 " + (1000 + i * 137) + " " + (2000 + i * 91),
			  :salary = 3200 + (i * 613) % 5200, :avatar = "images/avatar" + (i % 6 + 1) + ".png" ]
	}
	return aRows

# Sales transactions : list of hash tables (month x region x product)
func sampleSales
	aMonths = [ "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" ]
	aRegions = [ "North", "South", "East" ]
	aProducts = [ [ "AeroBook 14", "Computers", 1250 ], [ "NovaPhone X", "Mobile", 900 ], [ "StudioBeat Pro", "Audio", 250 ],
		      [ "PulseWatch S3", "Mobile", 200 ], [ "LensMaster R7", "Computers", 1600 ], [ "BassCube Mini", "Audio", 80 ] ]
	aRows = []
	for m = 1 to 12 {
		for r = 1 to 3 {
			nLenProducts = len(aProducts)
			for p = 1 to nLenProducts {
				nUnits = 4 + (m * 7 + r * 5 + p * 3) % 9 + floor(m / 3)
				nSales = nUnits * aProducts[p][3]
				nCost = nSales * (0.55 + ((m + p) % 4) * 0.04)
				aRows + [ :month = aMonths[m], :region = aRegions[r], :category = aProducts[p][2],
					  :product = aProducts[p][1], :sales = nSales, :cost = floor(nCost) ]
			}
		}
	}
	return aRows

func sampleGrades
	# 3 classes x 34 students : class, student, math, science, english, history
	aFirst = [ "Adam", "Bella", "Carlos", "Dina", "Emil", "Farah", "Gabriel", "Hana", "Ibrahim", "Jasmin", "Karim", "Laila",
		   "Mazen", "Nour", "Omar", "Perla", "Qais", "Rana", "Sami", "Tala", "Usama", "Vera", "Wael", "Xena", "Yara", "Ziad" ]
	aLast = [ "Haddad", "Mansour", "Saleh", "Nasser", "Farouk", "Khoury", "Barakat", "Aziz", "Darwish", "Hakim", "Issa", "Jaber" ]
	aRows = []
	nLenFirst = len(aFirst)
	nLenLast = len(aLast)
	for c = 1 to 3 {
		for s = 1 to 34 {
			nSeed = c * 131 + s * 17
			aRows + [ :class = "Class " + char(64 + c) + (c + 6),
				  :student = aFirst[(s * 3 + c) % nLenFirst + 1] + " " + aLast[(s * 5 + c * 2) % nLenLast + 1],
				  :math = 35 + (nSeed * 7) % 66, :science = 40 + (nSeed * 11) % 61,
				  :english = 38 + (nSeed * 13) % 63, :history = 42 + (nSeed * 5) % 59 ]
		}
	}
	return aRows

func sampleStock
	# warehouse, category, item, qty, minqty, price
	aWare = [ "Cairo Central", "Alexandria Port", "Aswan South" ]
	aItems = [ [ "Laptop 14", "Computers", 1150 ], [ "Desktop Tower", "Computers", 720 ], [ "Monitor 24", "Displays", 190 ],
		   [ "Monitor 32", "Displays", 340 ], [ "Keyboard", "Accessories", 25 ], [ "Mouse", "Accessories", 14 ],
		   [ "USB-C Dock", "Accessories", 95 ], [ "Router", "Network", 70 ], [ "Switch 24p", "Network", 210 ],
		   [ "Label Printer", "Printers", 260 ], [ "Laser Printer", "Printers", 330 ], [ "Webcam", "Accessories", 45 ] ]
	aRows = []
	nLenWare = len(aWare)
	for w = 1 to nLenWare {
		nLenItems = len(aItems)
		for i = 1 to nLenItems {
			nSeed = w * 53 + i * 29
			nMin = 8 + (nSeed % 12)
			nQty = (nSeed * 7) % 60
			if (nSeed % 11) = 0 { nQty = 0 }
			aRows + [ :warehouse = aWare[w], :category = aItems[i][2], :item = aItems[i][1],
				  :qty = nQty, :minqty = nMin, :price = aItems[i][3] ]
		}
	}
	return aRows

func sampleAwards
	return [
		[ :name = "Layla Mahmoud", :course = "Advanced Ring Programming", :grade = "A+", :date = "12 March 2026", :id = "CERT-2026-0001" ],
		[ :name = "Youssef Farouk", :course = "RingQt Desktop Applications", :grade = "A", :date = "12 March 2026", :id = "CERT-2026-0002" ],
		[ :name = "Salma Nabil", :course = "Report Design Masterclass", :grade = "A-", :date = "14 March 2026", :id = "CERT-2026-0003" ]
	]
