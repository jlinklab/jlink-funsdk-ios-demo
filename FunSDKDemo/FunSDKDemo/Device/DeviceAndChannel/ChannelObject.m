//
//  ChannelObject.m
//  FunSDKDemo
//
//

#import "ChannelObject.h"

@implementation ChannelObject

- (instancetype)init {
    self = [super init];
    if (self) {
        _deviceMac = @"";
        _channelName = @"";
        _loginName = @"admin";
        _loginPsw = @"";
        _channelNumber = 0;
    }
    return self;
}
@end
