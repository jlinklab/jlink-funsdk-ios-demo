//
//  PlayMusicCtrlManager.h
//  iCSee
//
//  Created by Megatron on 2024/09/24
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^GetPlayMusicCtrlCallBack)(int result);
typedef void(^SetPlayMusicCtrlCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
  【PlayMusicCtrl】配置管理器
  */
@interface PlayMusicCtrlManager : NSObject
@property (nonatomic,copy) NSString *devID;
@property (nonatomic,strong) NSMutableDictionary *dicCfg;

@property (nonatomic,copy) GetPlayMusicCtrlCallBack getPlayMusicCtrlCallBack;
@property (nonatomic,copy) SetPlayMusicCtrlCallBack setPlayMusicCtrlCallBack;

/**
 * @brief 获取【PlayMusicCtrl】配置
 * @param devID 设备ID
 * @param completion GetPlayMusicCtrlCallBack
 * @return void
 */
- (void)requestPlayMusicCtrlWithDevice:(NSString *)devID completed:(GetPlayMusicCtrlCallBack)completion;

/**
 * @brief 保存【PlayMusicCtrl】配置
 * @param completion SetPlayMusicCtrlCallBack
 * @return void
 */
- (void)requestSavePlayMusicCtrlCompleted:(SetPlayMusicCtrlCallBack)completion;

/*
  获取和设置【Play】配置项
  */
- (int)play;
- (void)setPlay:(int)play;

/*
  获取和设置【Music】配置项
  */
- (int)music;
- (void)setMusic:(int)music;

/*
  获取和设置【Loop】配置项
  */
- (int)loop;
- (void)setLoop:(int)loop;

/*
  获取和设置【volume】配置项
  */
- (int)volume;

- (void)setVolume:(int)volume;

 /*
   获取和设置【SelMusicNum】配置项
   */
 - (int)SelMusicNum;
 - (void)setSelMusicNum:(int)selMusicNum;

 /*
  获取和设置【Dev.MusicInfo】配置项
  */
- (NSArray *)MusicInfo;
- (void)setMusicInfo:(NSArray *)MusicInfo;

@end

NS_ASSUME_NONNULL_END






