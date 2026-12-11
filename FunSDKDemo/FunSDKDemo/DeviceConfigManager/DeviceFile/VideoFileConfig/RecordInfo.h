//
//  RecordInfo.h
//  FunSDKDemo
//
//
/*****
 *
 * 按文件查询录像的结果保存对象，包含三个属性，文件名称、录像类型、录像大小、开始时间、结束时间
 *
 *
 *****/
#import <Foundation/Foundation.h>

@interface RecordInfo : NSObject

typedef struct SYSTEM_TIME {
    int  year;
    int  month;
    int  day;
    int  wday;
    int  hour;
    int  minute;
    int  second;
    int  isdst;
}SYSTEM_TIME;

@property (nonatomic,assign) NSInteger channelNo;
@property (nonatomic,assign) NSInteger fileType;
@property (nonatomic,retain) NSString  *fileName;
@property (nonatomic,assign) long      fileSize;
@property (nonatomic,assign) SYSTEM_TIME   timeBegin;
@property (nonatomic,assign) SYSTEM_TIME   timeEnd;
@property (nonatomic,retain) NSData  *imageData;

@end
