/// Built-in hints, English + Hinglish, keyed by the default category ids.
/// They seed the predictor; your own history and corrections outweigh them.
enum CategoryKeywords {
    static let all: [String: [String]] = [
        "cat_food": ["zomato", "swiggy", "panipuri", "pani puri", "golgappa", "gol gappa", "chai", "tea", "coffee", "nashta", "breakfast",
                     "lunch", "dinner", "khana", "restaurant", "cafe", "dhaba", "pizza", "burger", "biryani", "samosa", "vada pav",
                     "vadapav", "dosa", "idli", "maggi", "momos", "chaat", "bhel", "juice", "icecream", "ice cream", "mithai", "sweets",
                     "bakery", "snacks", "canteen", "mess", "tiffin", "dominos", "mcdonalds", "kfc", "starbucks", "thali", "paratha"],
        "cat_groceries": ["grocery", "kirana", "sabzi", "sabji", "vegetables", "fruits", "doodh", "dudh", "milk", "atta", "rice", "dal",
                          "bigbasket", "blinkit", "zepto", "dmart", "instamart", "jiomart", "ration", "eggs", "anda", "bread", "oil"],
        "cat_transport": ["uber", "ola", "rapido", "auto", "rickshaw", "cab", "taxi", "petrol", "diesel", "fuel", "cng", "metro", "bus",
                          "train", "local", "parking", "toll", "fastag", "bike service", "puncture"],
        "cat_shopping": ["amazon", "flipkart", "myntra", "ajio", "meesho", "nykaa", "clothes", "kapde", "shirt", "tshirt", "jeans", "shoes",
                         "chappal", "mall", "shopping", "gift", "watch"],
        "cat_subscriptions": ["recharge", "netflix", "spotify", "prime", "hotstar", "youtube premium", "jio", "airtel", "subscription",
                              "icloud", "chatgpt", "zee5", "sonyliv"],
        "cat_bills": ["bill", "bijli", "electricity", "light bill", "water", "pani bill", "gas", "cylinder", "rent", "kiraya", "wifi",
                      "broadband", "emi", "insurance", "maintenance", "society"],
        "cat_health": ["medical", "medicine", "dawai", "dawa", "doctor", "hospital", "clinic", "pharmacy", "chemist", "apollo", "lab test",
                       "dentist", "checkup", "tablets", "gym"],
        "cat_entertainment": ["movie", "film", "pvr", "inox", "bookmyshow", "concert", "game", "gaming", "party", "pub", "bowling"],
        "cat_personal_care": ["haircut", "salon", "parlour", "parlor", "barber", "spa", "shave", "grooming", "facial", "waxing", "cosmetics"],
        "cat_travel": ["flight", "hotel", "irctc", "trip", "tour", "makemytrip", "goibibo", "holiday", "oyo", "airbnb", "ticket", "resort"],
        // Credits
        "inc_salary": ["salary", "payroll", "stipend", "pagaar", "tankhwa"],
        "inc_refund": ["refund", "return", "reversal", "wapas"],
        "inc_cashback": ["cashback", "cash back", "reward", "scratch card"],
        "inc_interest": ["interest", "fd", "dividend", "byaj"],
        "inc_freelance": ["freelance", "client", "invoice", "project payment", "consulting"],
        "inc_gift": ["shagun", "birthday money", "gifted"],
    ]
}
