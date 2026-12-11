//
//  FbExtraStateCtrlManager.h
//   
//
//  Created by Tony Stark on 2022/5/21.
//  Copyright © 2022 jftech. All rights reserved.
//

#import "FunSDKBaseObject.h"

typedef void(^GetFbExtraStateCtrlCallBack)(int result);
typedef void(^SetFbExtraStateCtrlCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
 状态灯提示音配置管理器
 */
@interface FbExtraStateCtrlManager : FunSDKBaseObject

@property (nonatomic,copy) GetFbExtraStateCtrlCallBack getFbExtraStateCtrlCallBack;
@property (nonatomic,copy) SetFbExtraStateCtrlCallBack setFbExtraStateCtrlCallBack;

//MARK: 状态灯开关
@property (nonatomic,assign) int iStatueLed;
//MARK: 提示音开关
@property (nonatomic,assign) int iVoiceTip;

//MARK: SDK请求
- (void)requestGetFbExtraStateCtrlCfg:(NSString *)devID completed:(GetFbExtraStateCtrlCallBack)completion;

- (void)requestSetFbExtraStateCtrlCfgCompleted:(SetFbExtraStateCtrlCallBack)completion;

@end

NS_ASSUME_NONNULL_END
