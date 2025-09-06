//
//  PlayMusicCtrlManager.m
//  iCSee
//
//  Created by Megatron on 2024/09/24
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import "PlayMusicCtrlManager.h"
#import <FunSDK/FunSDK.h>
#import "NSString+Utils.h"
#import "NSDictionary+Extension.h"

@interface PlayMusicCtrlManager ()

@property (nonatomic,assign) int msgHandle;


@end
@implementation PlayMusicCtrlManager

- (instancetype)init{
    self = [super init];
    if (self) {
        self.msgHandle = FUN_RegWnd((__bridge LP_WND_OBJ)self);
    }

    return self;
}

- (void)dealloc{
    FUN_UnRegWnd(self.msgHandle);
    self.msgHandle = -1;
}

//MARK: 获取【PlayMusicCtrl】配置
- (void)requestPlayMusicCtrlWithDevice:(NSString *)devID completed:(GetPlayMusicCtrlCallBack)completion{
    self.devID = devID;
    self.getPlayMusicCtrlCallBack = completion;

    NSString *cfgName = @"PlayMusicCtrl";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001"};
    NSString *str = [NSString convertToJSONData:dic];
    int size = [NSString getCharArraySize:str];
    char cfg[size];
    memcpy(cfg, [str cStringUsingEncoding:NSUTF8StringEncoding], 2*[str length]);

    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1042, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1042);
}

//MARK: 保存【PlayMusicCtrl】配置
- (void)requestSavePlayMusicCtrlCompleted:(GetPlayMusicCtrlCallBack)completion{
    self.setPlayMusicCtrlCallBack = completion;

    if (!self.dicCfg) {
        [self sendSetPlayMusicCtrlResult:-1];
        return;
    }

    NSString *cfgName = @"PlayMusicCtrl";
    NSDictionary *dic = @{@"Name":cfgName,@"SessionID":@"0x0000000001",cfgName:self.dicCfg};
    NSString *str = [NSString convertToJSONData:dic];
    int size = [NSString getCharArraySize:str];
    char cfg[size];
    memcpy(cfg, [str cStringUsingEncoding:NSUTF8StringEncoding], 2*[str length]);

    FUN_DevCmdGeneral(self.msgHandle, self.devID.UTF8String, 1040, cfgName.UTF8String, -1, 15000, cfg, (int)strlen(cfg) + 1, -1, 1040);
}

//MARK: 获取和设置【Play】配置项
- (int)play{
    if (self.dicCfg) {
        int play = [[self.dicCfg objectForKey:@"Play"] intValue];
        return play;
    }

    return 0;
}

- (void)setPlay:(int)play{
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:play] forKey:@"Play"];
    }
}

//MARK: 获取和设置【Music】配置项
- (int)music{
    if (self.dicCfg) {
        int music = [[self.dicCfg objectForKey:@"Music"] intValue];
        return music;
    }

    return 0;
}

- (void)setMusic:(int)music{
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:music] forKey:@"Music"];
    }
}

//MARK: 获取和设置【Loop】配置项
- (int)loop{
    if (self.dicCfg) {
        int loop = [[self.dicCfg objectForKey:@"Loop"] intValue];
        return loop;
    }

    return 0;
}

- (void)setLoop:(int)loop{
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:loop] forKey:@"Loop"];
    }
}

//MARK: 获取和设置【Volime】配置项
- (int)volume{
    if (self.dicCfg) {
        int volume = [[self.dicCfg objectForKey:@"Volume"] intValue];
        return volume;
    }

    return 0;
}

- (void)setVolume:(int)volume{
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:volume] forKey:@"Volume"];
    }
}


//MARK: 获取和设置【SelMusicNum】配置项
- (int)SelMusicNum {
    if (self.dicCfg) {
        int selMusicNum = [[self.dicCfg objectForKey:@"SelMusicNum"] intValue];
        return selMusicNum;
    }

    return 0;
}
- (void)setSelMusicNum:(int)selMusicNum {
    if (self.dicCfg) {
        [self.dicCfg setObject:[NSNumber numberWithInt:selMusicNum] forKey:@"SelMusicNum"];
    }
}
//MARK: 获取和设置【Dev.MusicInfo】配置项
- (NSArray *)MusicInfo{
    if (self.dicCfg) {
        NSArray *MusicInfo = [self.dicCfg objectForKey:@"Dev.MusicInfo"];
        return MusicInfo;
    }

    return nil;
}

- (void)setMusicInfo:(NSArray *)MusicInfo{
    if (self.dicCfg) {
        [self.dicCfg setObject:MusicInfo forKey:@"Dev.MusicInfo"];
    }
}

- (void)sendGetPlayMusicCtrlResult:(int)result{
    if (self.getPlayMusicCtrlCallBack) {
        self.getPlayMusicCtrlCallBack(result);
    }
}

- (void)sendSetPlayMusicCtrlResult:(int)result{
    if (self.setPlayMusicCtrlCallBack) {
        self.setPlayMusicCtrlCallBack(result);
    }
}

//MARK: FunSDK CallBack
- (void)OnFunSDKResult:(NSNumber *) pParam{
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    switch (msg->id) {
        case EMSG_DEV_CMD_EN:
        {
            if (msg->seq == 1042) {
                if (msg->param1 >= 0) {
                    NSDictionary *jsonDic = [NSDictionary dictionaryFromData:msg->pObject];
                    if (jsonDic && [jsonDic isKindOfClass:[NSDictionary class]]) {
                        NSDictionary *dicInfo = [jsonDic objectForKey:@"PlayMusicCtrl"];
                        if (dicInfo && [dicInfo isKindOfClass:[NSDictionary class]]) {
                            self.dicCfg = [dicInfo mutableCopy];
                            [self sendGetPlayMusicCtrlResult:msg->param1];
                            return;
                        }
                    }
                }

                [self sendGetPlayMusicCtrlResult:-1];
            }else if (msg->seq == 1040){
                [self sendSetPlayMusicCtrlResult:msg->param1];
            }
        }
            break;
        default:
            break;
    }
}

@end







