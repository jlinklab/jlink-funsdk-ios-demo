//
//  DevMultileCloudPlayManager.m
//  FunSDKDemo
//
//  Created by zhang on 2025/6/4.
//  Copyright © 2025 zhang. All rights reserved.
//

#import "DevMultileCloudPlayManager.h"

@implementation DevMultileCloudPlayManager

- (instancetype)init {
    self = [super init];
    if (self) {
        _playViewArray = [[NSMutableArray alloc] initWithCapacity:0];
        _viewChannelArray = [[NSMutableArray alloc] initWithCapacity:0];
    }
    return self;
}
-(void)startMultilePlayCloudVideo:(NSDate*)date {
    NSMutableArray *channellist = [NSMutableArray arrayWithCapacity:0];
    for (NSString *string in self.viewChannelArray) {
        [channellist addObject:@{@"channel":[NSNumber numberWithInt:[string intValue]],@"seq":[NSNumber numberWithInt:[string intValue]],@"user":[NSNumber numberWithInt:self.msgHandle]}];
    }
    
    NSString *st = [self gettimeString:date st:YES];
    NSString *et = [self gettimeString:date st:NO];
    NSString *msg = @"video_play";
    NSMutableDictionary *dicRequest = [@{@"msg":msg,@"sn":self.devID,@"st":st,@"et":et,@"channellist":channellist} mutableCopy];
    
    NSString *requestStr = [NSString convertToJSONData:dicRequest];
    self.player = Fun_MultiMediaCloudStorageRecordPlay(requestStr.UTF8String, (__bridge LP_WND_OBJ)self.playViewArray, (int)self.viewChannelArray.count, NULL);
}

//多目多码流设备抓图
- (void)multileSnapImage {
    NSString *dateString = [NSString GetSystemTimeString];
    NSString *file = [NSString getPhotoPath];
    
    for (NSString *string in self.viewChannelArray) {
        int channel = [string intValue];
        int playHandle = Fun_GetMediaPlayerHandle(self.player, channel);
        NSString *pictureFilePath = [file stringByAppendingFormat:@"/%@_%d.jpg",dateString,channel];
        NSLog(@"multileSnapImage %@ %@ %i %i",self,self.devID,channel,playHandle);
        FUN_MediaSnapImage(playHandle, pictureFilePath.UTF8String, channel);
    }
}
//多目多码流设备录像
- (void)multileStartRecord {
    NSString *dateString = [NSString GetSystemTimeString];
    NSString *file = [NSString getVideoPath];
    
    for (NSString *string in self.viewChannelArray) {
        int channel = [string intValue];
        int playHandle = Fun_GetMediaPlayerHandle(self.player, channel);
        NSString *movieFilePath = [file stringByAppendingFormat:@"/%@_%d.mp4",dateString,channel];
        NSLog(@"multileStartRecord %@ %@ %i %i",self,self.devID,channel,playHandle);
        FUN_MediaStartRecord(playHandle, movieFilePath.UTF8String, channel);
    }
}
- (void)multileStopRecord {
    for (NSString *string in self.viewChannelArray) {
        int channel = [string intValue];
        int playHandle = Fun_GetMediaPlayerHandle(self.player, channel);
        NSLog(@"multileSnapImage %@ %@ %i %i",self,self.devID,channel,playHandle);
        FUN_MediaStopRecord(playHandle,channel);
    }
}

- (NSString*)gettimeString:(NSDate*)date st:(BOOL)st{
    int hour = [NSDate getHourFormDate:date];
    int minute = [NSDate getMinuteFormDate:date];
    int second = [NSDate getSecondFormDate:date];
    int year = [NSDate getYearFormDate:date];
    int month = [NSDate getMonthFormDate:date];
    int day = [NSDate getDayFormDate:date];
    
    if (st) {
        //获取开始时间，也就是传入的时间点,不需要再处理
    }else{
        //获取结束时间，也就是当天的23:59:59。也可以按自己想要的结束时间来传入
        hour = 23;
        minute = 59;
        second = 59;
    }
    NSString *dateString = [NSString stringWithFormat:@"%04d-%02d-%02d %02d:%02d:%02d",year,month,day,hour,minute,second];
    return dateString;
}
@end
