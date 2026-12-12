import Testing
@testable import MisakiSwift

// Phonemes from misaki 0.9.4 en.G2P, with en_core_web_sm.
@Test func testSpokenNumbers() {
  let examples = [
    ("7.5", "sˈɛvən pYnt fˈIv", "sˈɛvᵊn pYnt fˈIv"),
    ("$45.99", "fˈɔɹTi fˈIv dˈɑləɹz ænd nˈIndi nˈIn sˈɛnts",
               "fˈɔːti fˈIv dˈɒləz and nˈInti nˈIn sˈɛnts"),
    ("£8.50", "ˈAt pˈWndz ænd fˈɪfti pˈɛns", "ˈAt pˈWndz and fˈɪfti pˈɛns"),
    ("2023", "twˈɛnti twˈɛnti θɹˈi", "twˈɛnti twˈɛnti θɹˈiː"),
    ("2024", "twˈɛnti twˈɛnti fˈɔɹ", "twˈɛnti twˈɛnti fˈɔː"),
    ("$0.50", "fˈɪfti sˈɛnts", "fˈɪfti sˈɛnts"),
    ("$1.01", "wˈʌn dˈɑləɹ ænd wˈʌn sˈɛnt", "wˈʌn dˈɒlə and wˈʌn sˈɛnt"),
    ("I paid $21.05.", "ˌI pˈAd twˈɛnti wˈʌn dˈɑləɹz ænd fˈIv sˈɛnts.",
                       "ˌI pˈAd twˈɛnti wˈʌn dˈɒləz and fˈIv sˈɛnts."),
    ("€1,234.56", "wˈʌn θˈWzᵊnd tˈu hˈʌndɹəd θˈɜɹTi fˈɔɹ jˈʊɹOz ænd fˈɪfti sˈɪks sˈɛnts",
                  "wˈʌn θˈWzᵊnd tˈuː hˈʌndɹəd θˈɜːti fˈɔː jˈʊəɹQz and fˈɪfti sˈɪks sˈɛnts")
  ]
  for british in [false, true] {
    let g2p = EnglishG2P(british: british)
    for (text, us, gb) in examples {
      let expected = british ? gb : us
      #expect(g2p.phonemize(text: text).0 == expected, "\(text), British = \(british)")
    }
  }
}

@Test func testCurrencyEndsWithTheAmount() {
  let g2p = EnglishG2P()
  let (speech, tokens) = g2p.phonemize(text: "$45.99, £8.50, 7.5.")
  #expect(speech == "fˈɔɹTi fˈIv dˈɑləɹz ænd nˈIndi nˈIn sˈɛnts, ˈAt pˈWndz ænd fˈɪfti pˈɛns, sˈɛvən pYnt fˈIv.")
  #expect(tokens.filter { $0.`_`.currency != nil }.map { $0.text } == ["45.99", "8.50"])
  #expect(g2p.phonemize(text: "$1.5").0 == "wˈʌn dˈɑləɹ ænd fˈɪfti sˈɛnts")
  #expect(g2p.phonemize(text: "7.05").0 == "sˈɛvən pYnt zˈɪɹO fˈIv")
}

@Test func testTwenties() {
  let words = EnglishNum2Word()
  #expect(words.convert(20) == "twenty")
  #expect(words.convert(21) == "twenty-one")
  #expect(words.convert(29) == "twenty-nine")
  #expect(words.convert(2024, to: .year) == "twenty twenty-four")
}

@Test func testReadInContext() {
  for british in [false, true] {
    let g2p = EnglishG2P(british: british)
    let present = british ? "ɹˈiːd" : "ɹˈid"
    let past = "ɹˈɛd"
    let examples = [
      ("Yesterday I read a book.", [past]),
      ("I read the book yesterday.", [past]),
      ("I read it last week.", [past]),
      ("I have read it.", [past]),
      ("She read a book.", [past]),
      ("He will read a book.", [present]),
      ("Did he read it?", [present]),
      ("I didn't read it yesterday.", [present]),
      ("I've read it.", [past]),
      ("I haven't read it.", [past]),
      ("I read books every day.", [present]),
      ("Did you read it yesterday?", [present]),
      ("I was told to read it yesterday.", [present]),
      ("I read it yesterday and I will read it tomorrow.", [past, present]),
      ("Yesterday I read a book. I read every day.", [past, present]),
      ("I [read](/custom/) it yesterday.", ["custom"])
    ]
    for (text, expected) in examples {
      let tokens = g2p.phonemize(text: text).1
      let pronunciations = tokens.filter { $0.text == "read" }.compactMap { $0.phonemes }
      #expect(pronunciations == expected, "\(text), British = \(british)")
    }
  }
}
