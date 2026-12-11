//
//  FbExtraStateCtrlManager.m
//   
//
//  Created by Tony Stark on 2022/5/21.
//  Copyright © 2022 jftech. All rights reserved.
//

#import "FbExtraStateCtrlManager.h"
#import <FunSDK/FunSDK.h>
#import "DeviceConfig.h"
#import "FbExtraStateCtrl.h"

@interface FbExtraStateCtrlManager () <DeviceConfigDelegate>
{
    FbExtraStateCtrl jFbExtraStateCtrl;
}
@end
@implementation FbExtraStateCtrlManager

//MARK: SDK请求
- (void)requestGetFbExtraStateCtrlCfg:(NSString *)devID completed:(GetFbExtraStateCtrlCallBack)completion{
    self.devID = devID;
    self.getFbExtraStateCtrlCallBack = completion;

    DeviceConfig* devCfg1 = [[DeviceConfig alloc] initWithJObject:&jFbExtraStateCtrl];
    devCfg1.devId = self.devID;
    devCfg1.channel = -1;
    devCfg1.isGet = YES;
    devCfg1.delegate = self;
    [self requestGetConfig:devCfg1];
}

- (void)requestSetFbExtraStateCtrlCfgCompleted:(SetFbExtraStateCtrlCallBack)completion{
    self.setFbExtraStateCtrlCallBack = completion;
    
    jFbExtraStateCtrl.ison = self.iStatueLed;
    jFbExtraStateCtrl.PlayVoiceTip = self.iVoiceTip;
    DeviceConfig* devCfg1 = [[DeviceConfig alloc] initWithJObject:&jFbExtraStateCtrl];
    devCfg1.devId = self.devID;
    devCfg1.channel = -1;
    devCfg1.isSet = YES;
    devCfg1.delegate = self;
    [self requestSetConfig:devCfg1];
}


//MARK: SDK回调
- (void)getConfig:(DeviceConfig *)config result:(int)result{
    if (result >= 0) {
        self.iStatueLed = jFbExtraStateCtrl.ison.Value();
        self.iVoiceTip = jFbExtraStateCtrl.PlayVoiceTip.Value();
    }
    
    if (self.getFbExtraStateCtrlCallBack) {
        self.getFbExtraStateCtrlCallBack(result);
    }
}

- (void)setConfig:(DeviceConfig *)config result:(int)result{
    if (self.setFbExtraStateCtrlCallBack) {
        self.setFbExtraStateCtrlCallBack(result);
    }
}

@end
