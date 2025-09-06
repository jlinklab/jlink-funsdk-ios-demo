//
//  MusicCtrlLisenManager.h
//   iCSee
//
//  Created by kevin on 2024/9/26.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FunSDKBaseObject.h"

typedef void (^DevMusicCtrlResult)(NSDictionary * _Nullable dic);

NS_ASSUME_NONNULL_BEGIN

@interface MusicCtrlLisenManager : FunSDKBaseObject
@property (nonatomic, copy) DevMusicCtrlResult devMusicCtrlResult;


-(void)getDeviceMusicCtrlWithDevID:(NSString *)devID;

-(void)StopUploadDeviceMusicCtrlState:(NSString *)devID;

-(void)lisenceGetDeviceMusicCtrlWithDevIDResult:(DevMusicCtrlResult)completion;
@end

NS_ASSUME_NONNULL_END
