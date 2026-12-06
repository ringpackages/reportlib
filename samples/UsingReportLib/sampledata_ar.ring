# Arabic sample data (UTF-8) for the Arabic sample reports
# Loaded by the ar_*_report.ring programs

func arEmployees
	# 4 departments x 8 employees : id, name, job, city, hired, salary, department
	aDept = [ "الإدارة العامة", "المبيعات", "المحاسبة", "تقنية المعلومات" ]
	aFirst = [ "أحمد", "محمد", "محمود", "خالد", "عمر", "يوسف", "إبراهيم", "علي", "سامي", "طارق",
		   "فاطمة", "ليلى", "سارة", "هدى", "مريم", "نور", "رنا", "سلمى" ]
	aLast = [ "الحسن", "المصري", "الشامي", "العلي", "النجار", "الخطيب", "الحداد", "السعدي", "القاسم", "البغدادي" ]
	aJobs = [ [ "مدير عام", "مدير مكتب", "سكرتير تنفيذي", "مستشار قانوني", "منسق إداري", "مساعد إداري", "موظف استقبال", "مسؤول أرشيف" ],
		  [ "مدير مبيعات", "مندوب مبيعات", "مندوب مبيعات", "أخصائي عملاء", "مسؤول تسويق", "مندوب مبيعات", "منسق مبيعات", "مسؤول معارض" ],
		  [ "مدير مالي", "محاسب أول", "محاسب", "محاسب", "أمين صندوق", "مدقق حسابات", "مسؤول رواتب", "مساعد محاسب" ],
		  [ "مدير تقنية", "مطور برمجيات", "مطور برمجيات", "مهندس شبكات", "محلل نظم", "مسؤول دعم فني", "مصمم واجهات", "مسؤول قواعد بيانات" ] ]
	aCity = [ "القاهرة", "الرياض", "عمّان", "دبي", "الدار البيضاء", "بيروت" ]
	aRows = []
	nId = 1000
	nLenDept = len(aDept)
	nLenFirst = len(aFirst)
	nLenLast = len(aLast)
	nLenCity = len(aCity)
	for d = 1 to nLenDept {
		for e = 1 to 8 {
			nId++
			nSeed = d * 37 + e * 11
			aRows + [ :id = nId,
				  :name = aFirst[(nSeed * 3) % nLenFirst + 1] + " " + aLast[(nSeed * 7) % nLenLast + 1],
				  :job = aJobs[d][e],
				  :city = aCity[(nSeed * 5) % nLenCity + 1],
				  :hired = rptTwo(1 + (nSeed * 3) % 28) + "/" + rptTwo(1 + (nSeed * 7) % 12) + "/" + (2012 + (nSeed * 5) % 13),
				  :salary = 3200 + (nSeed * 211) % 6800,
				  :department = aDept[d] ]
		}
	}
	return aRows

func rptTwo n
	if n < 10 { return "0" + n }
	return "" + n

func arInvoiceItems
	return [
		[ :product = "حاسوب محمول 14 بوصة", :note = "ضمان سنتين", :qty = 3, :price = 1150 ],
		[ :product = "شاشة 27 بوصة", :note = "دقة عالية", :qty = 6, :price = 245.5 ],
		[ :product = "لوحة مفاتيح عربية/إنجليزية", :note = "لاسلكية", :qty = 10, :price = 32 ],
		[ :product = "فأرة لاسلكية", :note = "", :qty = 10, :price = 18.75 ],
		[ :product = "طابعة ليزر ملونة", :note = "شبكية", :qty = 2, :price = 420 ],
		[ :product = "جهاز توجيه (راوتر)", :note = "ثنائي النطاق", :qty = 4, :price = 85 ],
		[ :product = "كابل شبكة 20 متر", :note = "", :qty = 15, :price = 6.5 ],
		[ :product = "وحدة تخزين خارجية 2 تيرا", :note = "USB 3.0", :qty = 5, :price = 78 ],
		[ :product = "كاميرا اجتماعات", :note = "بدقة 4K", :qty = 2, :price = 190 ]
	]

func arGrades
	# 3 classes x 20 students : class, student, arabic, math, science, english
	aFirst = [ "أحمد", "سارة", "خالد", "مريم", "يوسف", "نور", "عمر", "هدى", "طارق", "ليلى",
		   "سامي", "رنا", "علي", "سلمى", "محمود", "فاطمة", "إبراهيم", "دانة", "زياد", "جنى" ]
	aLast = [ "الحسن", "المصري", "الشامي", "العلي", "النجار", "الخطيب", "الحداد", "السعدي" ]
	aClass = [ "الصف الأول", "الصف الثاني", "الصف الثالث" ]
	aRows = []
	nLenFirst = len(aFirst)
	nLenLast = len(aLast)
	for c = 1 to 3 {
		for s = 1 to 20 {
			nSeed = c * 131 + s * 17
			aRows + [ :class = aClass[c],
				  :student = aFirst[(s + c * 3) % nLenFirst + 1] + " " + aLast[(s * 5 + c * 2) % nLenLast + 1],
				  :arabic = 38 + (nSeed * 7) % 63, :math = 33 + (nSeed * 11) % 68,
				  :science = 40 + (nSeed * 13) % 61, :english = 36 + (nSeed * 5) % 65 ]
		}
	}
	return aRows

func arStock
	# warehouse, category, item, qty, minqty, price
	aWare = [ "مستودع القاهرة", "مستودع الرياض", "مستودع دبي" ]
	aItems = [ [ "حاسوب محمول", "أجهزة", 1150 ], [ "حاسوب مكتبي", "أجهزة", 720 ], [ "شاشة 24 بوصة", "شاشات", 190 ],
		   [ "شاشة 32 بوصة", "شاشات", 340 ], [ "لوحة مفاتيح", "ملحقات", 25 ], [ "فأرة", "ملحقات", 14 ],
		   [ "محطة ربط USB-C", "ملحقات", 95 ], [ "راوتر", "شبكات", 70 ], [ "سويتش 24 منفذ", "شبكات", 210 ],
		   [ "طابعة ملصقات", "طابعات", 260 ], [ "طابعة ليزر", "طابعات", 330 ], [ "كاميرا ويب", "ملحقات", 45 ] ]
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

func arSales
	# month, region, category, sales
	aMonths = [ "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو" ]
	aRegion = [ "القاهرة", "الإسكندرية", "الرياض", "جدة", "دبي", "عمّان" ]
	aCat = [ "إلكترونيات", "أثاث", "ملابس", "أغذية" ]
	aRows = []
	nLenMonths = len(aMonths)
	for m = 1 to nLenMonths {
		nLenRegion = len(aRegion)
		for r = 1 to nLenRegion {
			nLenCat = len(aCat)
			for c = 1 to nLenCat {
				nSeed = m * 31 + r * 17 + c * 7
				aRows + [ :month = aMonths[m], :region = aRegion[r], :category = aCat[c],
					  :sales = 4000 + (nSeed * 977) % 26000 ]
			}
		}
	}
	return aRows

func arAwards
	return [
		[ :name = "إيلاف إبراهيم", :course = "البرمجة المتقدمة بلغة رنج", :grade = "امتياز", :date = "12/03/2026", :id = "CERT-2026-0001" ],
		[ :name = "يوسف فاروق المصري", :course = "تطبيقات سطح المكتب باستخدام RingQt", :grade = "جيد جداً", :date = "12/03/2026", :id = "CERT-2026-0002" ],
		[ :name = "سلمى نبيل الشامي", :course = "تصميم التقارير الاحترافية", :grade = "امتياز", :date = "14/03/2026", :id = "CERT-2026-0003" ]
	]

func arProducts
	# bilingual price list : code, arabic name, english name, unit, price, image
	return [
		[ :code = "P-101", :ar = "قهوة عربية فاخرة", :en = "Premium Arabic Coffee", :unit = "كيلو", :price = 42.5, :image = "images/product1.png" ],
		[ :code = "P-102", :ar = "تمر مجدول", :en = "Medjool Dates", :unit = "كيلو", :price = 31, :image = "images/product2.png" ],
		[ :code = "P-103", :ar = "زيت زيتون بكر", :en = "Extra Virgin Olive Oil", :unit = "لتر", :price = 18.75, :image = "images/product3.png" ],
		[ :code = "P-104", :ar = "عسل سدر طبيعي", :en = "Natural Sidr Honey", :unit = "500 غ", :price = 55, :image = "images/product4.png" ],
		[ :code = "P-105", :ar = "زعتر بلدي", :en = "Wild Thyme (Zaatar)", :unit = "كيلو", :price = 12.4, :image = "images/product5.png" ],
		[ :code = "P-106", :ar = "هيل أخضر", :en = "Green Cardamom", :unit = "250 غ", :price = 26, :image = "images/product6.png" ],
		[ :code = "P-107", :ar = "ماء ورد", :en = "Rose Water", :unit = "زجاجة", :price = 7.9, :image = "images/product1.png" ],
		[ :code = "P-108", :ar = "لوز محمص", :en = "Roasted Almonds", :unit = "كيلو", :price = 29.5, :image = "images/product2.png" ]
	]

func arContacts
	return [
		[ :name = "د. أحمد الحسن", :title = "مدير المشاريع", :phone = "+20 100 123 4567", :email = "ahmad@example.com", :city = "القاهرة", :avatar = "images/avatar1.png" ],
		[ :name = "م. سارة المصري", :title = "مهندسة برمجيات", :phone = "+966 55 234 5678", :email = "sara@example.com", :city = "الرياض", :avatar = "images/avatar2.png" ],
		[ :name = "أ. خالد الشامي", :title = "محاسب قانوني", :phone = "+971 50 345 6789", :email = "khaled@example.com", :city = "دبي", :avatar = "images/avatar3.png" ],
		[ :name = "مريم العلي", :title = "مديرة التسويق", :phone = "+962 79 456 7890", :email = "mariam@example.com", :city = "عمّان", :avatar = "images/avatar4.png" ],
		[ :name = "يوسف النجار", :title = "مسؤول الدعم الفني", :phone = "+212 661 567 890", :email = "youssef@example.com", :city = "الدار البيضاء", :avatar = "images/avatar5.png" ],
		[ :name = "نور الخطيب", :title = "مصممة واجهات", :phone = "+961 3 678 901", :email = "nour@example.com", :city = "بيروت", :avatar = "images/avatar6.png" ]
	]
