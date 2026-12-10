import Testing
@testable import Expy

struct AmountCalcTests {
    private func typed(_ keys: String...) -> String { keys.reduce("") { AmountCalc.press($0, $1) } }

    @Test func addsAndWorksLeftToRight() {
        let e = typed("2", "5", "0", "+", "1", "2", "0")
        #expect(e == "250+120")
        #expect(AmountCalc.amount(e) == "370")
        #expect(AmountCalc.value(typed("1", "0", "0", "+", "5", "0", "×", "2")) == 300)
        #expect(AmountCalc.display("1200÷3") == "1,200 ÷ 3")
        #expect(AmountCalc.amount("1200÷3") == "400")
    }

    @Test func percentIsAShareOfTheTotalSoFar() {
        #expect(AmountCalc.value("500−10%") == 450)
        #expect(AmountCalc.value("200+18%") == 236)
        #expect(AmountCalc.value("50%") == 0.5)
        #expect(AmountCalc.value("400×25%") == 100)
    }

    @Test func operatorsReplaceEachOtherAndNeedANumberFirst() {
        #expect(typed("+") == "")
        #expect(typed("5", "+", "×") == "5×")
        #expect(typed("5", "%", "%") == "5%")
        #expect(typed("5", "%", "3") == "5%")
        #expect(AmountCalc.amount("250+") == "250")
    }

    @Test func eachNumberKeepsThePlainAmountRules() {
        #expect(typed("1", ".", "2", "3", "4") == "1.23")
        #expect(typed("1", "+", ".", "5") == "1+0.5")
        #expect(typed("0", "0", "7") == "7")
        #expect(typed("5", "00") == "500")
        #expect(AmountCalc.backspace("250+1") == "250+")
    }

    @Test func nothingToSaveWhenTheSumIsNotPositive() {
        #expect(AmountCalc.amount("100−200") == "")
        #expect(AmountCalc.amount("") == "")
        #expect(AmountCalc.amount("5÷0") == "5")
    }
}
