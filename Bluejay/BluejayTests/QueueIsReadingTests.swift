//
//  QueueIsReadingTests.swift
//  BluejayTests
//

import CoreBluetooth
import XCTest
@testable import Bluejay

final class QueueIsReadingTests: XCTestCase {

    private let readCharacteristic = CharacteristicIdentifier(uuid: "2A19", service: ServiceIdentifier(uuid: "180F"))
    private let otherCharacteristic = CharacteristicIdentifier(uuid: "2A1A", service: ServiceIdentifier(uuid: "180F"))

    // Queue holds Bluejay weakly: keep it alive for the test.
    private let bluejay = Bluejay()
    // Never started: operations stay queued without being run.
    private lazy var queue = Queue(bluejay: bluejay)

    func test_isReading_whenReadRunsOnSameCharacteristic_returnsTrue() {
        queue.add(ReadOperationStub(characteristicIdentifier: readCharacteristic, state: .running))

        XCTAssertTrue(queue.isReading(characteristic: readCharacteristic))
    }

    func test_isReading_whenReadRunsOnAnotherCharacteristic_returnsFalse() {
        queue.add(ReadOperationStub(characteristicIdentifier: readCharacteristic, state: .running))

        XCTAssertFalse(queue.isReading(characteristic: otherCharacteristic))
    }

    func test_isReading_whenReadIsNotStarted_returnsFalse() {
        queue.add(ReadOperationStub(characteristicIdentifier: readCharacteristic, state: .notStarted))

        XCTAssertFalse(queue.isReading(characteristic: readCharacteristic))
    }

    func test_isReading_whenQueueIsEmpty_returnsFalse() {
        XCTAssertFalse(queue.isReading(characteristic: readCharacteristic))
    }
}

/// A read operation whose state is set by the test; never started by the queue.
private final class ReadOperationStub: ReadOperation {
    var queue: Queue?
    let state: QueueableState
    let characteristicIdentifier: CharacteristicIdentifier

    var peripheral: CBPeripheral {
        fatalError("CBPeripheral cannot be instantiated in tests and is not used by Queue.isReading")
    }

    init(characteristicIdentifier: CharacteristicIdentifier, state: QueueableState) {
        self.characteristicIdentifier = characteristicIdentifier
        self.state = state
    }

    func start() {}
    func process(event: Event) {}
    func fail(_ error: Error) {}
}
