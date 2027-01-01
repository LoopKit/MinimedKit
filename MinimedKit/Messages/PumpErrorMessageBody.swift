//
//  PumpErrorMessageBody.swift
//  RileyLink
//
//  Created by Pete Schwamb on 5/10/17.
//  Copyright © 2017 LoopKit Authors. All rights reserved.
//

import Foundation

public enum PumpErrorCode: UInt8, CustomStringConvertible {
    // Seen for suspend, resume and temp basal during an empty reservoir alarm.
    case alarmActive         = 0x07
    // commandRefused can happen when temp basal type is set incorrectly, during suspended pump, or unfinished prime.
    case commandRefused      = 0x08
    case maxSettingExceeded  = 0x09
    // Sent while a bolus is running, or while a message, status or menu screen is open.
    case pumpBusy            = 0x0c
    case pageDoesNotExist    = 0x0d
    
    public var description: String {
        switch self {
        case .alarmActive:
            return LocalizedString("Pump has an active alarm", comment: "Pump error code returned while an alarm is active")
        case .commandRefused:
            return LocalizedString("Command refused", comment: "Pump error code returned when command refused")
        case .maxSettingExceeded:
            return LocalizedString("Max setting exceeded", comment: "Pump error code describing max setting exceeded")
        case .pumpBusy:
            return LocalizedString("Pump is busy", comment: "Pump error code when a bolus is running or a screen is open on the pump")
        case .pageDoesNotExist:
            return LocalizedString("History page does not exist", comment: "Pump error code when invalid history page is requested")
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .alarmActive:
            return LocalizedString("Check the pump and clear its alarm, then try again", comment: "Recovery suggestion when the pump has an active alarm")
        case .pumpBusy:
            return LocalizedString("Close any message or menu on the pump's screen and try again, or use the pump's own buttons", comment: "Recovery suggestion when the pump is busy")
        case .commandRefused:
            return LocalizedString("Check that the pump is not suspended or priming, or has a percent temp basal type", comment: "Suggestions for diagnosing a command refused pump error")
        default:
            return nil
        }
    }
}

public class PumpErrorMessageBody: DecodableMessageBody {
    public static let length = 1
    
    let rxData: Data
    public let errorCode: PartialDecode<PumpErrorCode, UInt8>
    
    public required init?(rxData: Data) {
        self.rxData = rxData
        let rawErrorCode = rxData[0]
        if let errorCode = PumpErrorCode(rawValue: rawErrorCode) {
            self.errorCode = .known(errorCode)
        } else {
            self.errorCode = .unknown(rawErrorCode)
        }
    }
    
    public var txData: Data {
        return rxData
    }

    public var description: String {
        return "PumpError(\(errorCode))"
    }
}
