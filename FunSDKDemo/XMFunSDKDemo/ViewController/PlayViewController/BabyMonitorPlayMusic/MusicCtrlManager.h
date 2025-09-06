//
//  MusicCtrlManager.h
//  iCSee
//
//  Created by Megatron on 2024/09/24
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^GetMusicCtrlCallBack)(int result);
typedef void(^SetMusicCtrlCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

/*
  【MusicCtrl】配置管理器
  */
@interface MusicCtrlManager : NSObject
@property (nonatomic,copy) NSString *devID;
@property (nonatomic,strong) NSMutableDictionary *dicCfg;
@property (nonatomic,copy) GetMusicCtrlCallBack getMusicCtrlCallBack;
@property (nonatomic,copy) SetMusicCtrlCallBack setMusicCtrlCallBack;

/**
 * @brief 获取【MusicCtrl】配置
 * @param devID 设备ID
 * @param completion GetMusicCtrlCallBack
 * @return void
 */
- (void)requestMusicCtrlWithDevice:(NSString *)devID completed:(GetMusicCtrlCallBack)completion;

/**
 * @brief 保存【MusicCtrl】配置
 * @param completion SetMusicCtrlCallBack
 * @return void
 */
- (void)requestSaveMusicCtrlCompleted:(SetMusicCtrlCallBack)completion;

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
  获取和设置【Dev.MusicInfo】配置项
  */
- (NSArray *)MusicInfo;
- (void)setMusicInfo:(NSArray *)MusicInfo;

@end

NS_ASSUME_NONNULL_END






