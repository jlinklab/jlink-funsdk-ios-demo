//
//  ObSysteminfo.m
//  FunSDKDemo
//
//

#import "ObSysteminfo.h"

@implementation ObSysteminfo
- (instancetype)init {
    self = [super init];
    if (self) {
        _deviceMac = @"";
        _channelNumber = 0;
        _type = -1;
        _eFunDevState = 0;
        _SerialNo = @"";
        _buildTime = @"";
        _softWareVersion = @"";
        _softWareVersion2 = @"";
        _hardWare = @"";
        _McuVersion = @"";
        _netType =NetTypeNone;
    }
    return self;
}
@end
