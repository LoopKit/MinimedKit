//
//  ReadPumpStatusMessageBody.swift
//  RileyLink
//
//  Created by Pete Schwamb on 7/31/16.
//  Copyright © 2016 LoopKit Authors. All rights reserved.
//

import Foundation

public class ReadPumpStatusMessageBody: DecodableMessageBody {

    public static var length: Int = 65

    public var txData: Data

    public let bolusing: Bool
    public let suspended: Bool

    /// The pump has been rewound and refuses doses until it is primed.
    public let needsPriming: Bool

    public required init?(rxData: Data) {
        guard rxData.count == type(of: self).length else {
            return nil
        }

        needsPriming = rxData[1] == 1
        bolusing = rxData[2] > 0
        suspended = rxData[3] > 0
        self.txData = rxData
    }

    public init(bolusing: Bool, suspended: Bool, needsPriming: Bool = false) {
        self.needsPriming = needsPriming
        self.bolusing = bolusing
        self.suspended = suspended
        self.txData = Data(hexadecimalString: "03\(needsPriming ? "01" : "03")\(bolusing ? "01" : "00")\(suspended ? "01" : "00")")!.paddedTo(length: 65)
    }

    public var description: String {
        return "ReadPumpStatus(bolusing:\(bolusing), suspended:\(suspended), needsPriming:\(needsPriming))"
    }
}
