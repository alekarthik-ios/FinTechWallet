//
//  SendMoneyViewModelTests.swift
//  FeatureSendMoney
//
//  Created by Karthik Ale on 9/12/26.
//

import XCTest
import SharedModels
@testable import FeatureSendMoney

@MainActor
final class SendMoneyViewModelTests: XCTestCase {
    
    var sut: SendMoneyViewModel!    //system under test
    var mockUseCase: MockSendMoneyUseCase!
    
    override func tearDown() {
        sut = nil
        mockUseCase = nil
        super.tearDown()
    }
    
    override func setUp() async throws {
        try await super.setUp()
        mockUseCase = MockSendMoneyUseCase()
        sut = SendMoneyViewModel(sendMoneyUseCase: mockUseCase)
    }
    
    
    func test_initialState_isIdle() {           //Test 1
        if case .idle = sut.state {} else {
            XCTFail("Expected idle, got \(sut.state)")
        }
    }
    
    func test_sendMoney_success() async {       //Test 2
        
        mockUseCase.resultToreturn = Transaction(id: UUID(), amount: 10.0, recipient: "mike", status: .completed, timestamp: Date())
        sut.amount = "100"
        sut.recipientId = "123"
        
        await sut.sendMoney()
        
        if case .success = sut.state {} else {
            XCTFail("Expected success, got \(sut.state)")
        }
        
    }
    
    func test_sendMoney_invalidAmount_failswithoutCallingUseCase() async {
        
        sut.amount = ""
        
        await sut.sendMoney()
        
        if case .failure = sut.state {} else {
            XCTFail("Expected failure, got \(sut.state)")
        }
        
        XCTAssertNil(mockUseCase.captureAmount, "use case should not be called for invalid input")
        
        
    }
    
    func test_SendMoney_useCasethrows_setsFailureState() async {
        
        sut.amount = "100"
        sut.recipientId = "123"
        mockUseCase.errorToReturn = NSError(domain: "test", code: 0, userInfo: nil)
        
        await sut.sendMoney()
        
        if case .failure = sut.state {} else {
            XCTFail("Expected failure, got \(sut.state)")
        }
    }
    
    func test_doubleTapSend_executesOnlyOnce() async {
        //Arrange
        let mock = MockSendMoneyUseCase()
        mock.delay = .milliseconds(100)
        mock.resultToreturn = Transaction(id: UUID(), amount: 10.0, recipient: "mike", status: .completed, timestamp: Date())
        let sut = SendMoneyViewModel(sendMoneyUseCase: mock)
        sut.amount = "25"
        sut.recipientId = "bob"
        
        //Act
        async let firstSend: Void = sut.sendMoney()
        async let secondSend:Void = sut.sendMoney()
        _ = await (firstSend, secondSend)
        
        //Assert
        XCTAssertEqual(mock.executeCallCount, 1)
    }
    
    func test_retryAfterTimeout_reusesSameKey() async {
        
        let mock = MockSendMoneyUseCase()
        mock.failFirstCall = true
        mock.resultToreturn = Transaction(id: UUID(), amount: 25, recipient: "bob", status: .completed, timestamp: Date())
        let sut = SendMoneyViewModel(sendMoneyUseCase: mock)
        sut.amount = "25"
        sut.recipientId = "bob"
        
        _ = await sut.sendMoney() // timeout
        _ = await sut.sendMoney() // user taps retry
        
        XCTAssertEqual(mock.receivedkeys.count, 2)
        XCTAssertEqual(mock.receivedkeys.first, mock.receivedkeys.last)
    }
    
    // FTW-5 test : edit the amount, then send -> a NEW key
    func test_editAmountAfterTimeout_thenSend_usesNewKey() async {
        let mock = MockSendMoneyUseCase()
        mock.failFirstCall = true
        mock.resultToreturn = Transaction(id: UUID(), amount: 30, recipient: "bob", status: .completed, timestamp: Date())
        let sut = SendMoneyViewModel(sendMoneyUseCase: mock)
        sut.amount = "25"
        sut.recipientId = "bob"
        
        await sut.sendMoney()   // timeout, key kept
        sut.amount = "30"       // edit -> key cleared
        await sut.sendMoney()
        
        XCTAssertEqual(mock.receivedkeys.count, 2)
        XCTAssertNotEqual(mock.receivedkeys.first, mock.receivedkeys.last)
    }
    
    // FTW-5 test : success, then the next send -> a NEW key
    func test_successThenNextSend_usesNewKey() async {
        let mock = MockSendMoneyUseCase()
        mock.resultToreturn = Transaction(id: UUID(), amount: 25, recipient: "bob", status: .completed, timestamp: Date())
        let sut = SendMoneyViewModel(sendMoneyUseCase: mock)
        sut.amount = "25"
        sut.recipientId = "bob"
        
        await sut.sendMoney()
        XCTAssertNil(sut.idempotencyKey, "key should be cleared after success")
        await sut.sendMoney()
        
        XCTAssertEqual(mock.receivedkeys.count, 2)
        XCTAssertNotEqual(mock.receivedkeys.first, mock.receivedkeys.last)
    }
    
}

