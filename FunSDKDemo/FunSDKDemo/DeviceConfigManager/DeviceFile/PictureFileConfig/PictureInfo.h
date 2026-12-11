//
//  PictureInfo.h
//  FunSDKDemo
//
//

#import <Foundation/Foundation.h>
#import "RecordInfo.h"

@interface PictureInfo : NSObject

@property (nonatomic,assign) NSInteger channelNo;
@property (nonatomic,assign) SYSTEM_TIME   timeBegin;
@property (nonatomic,assign) SYSTEM_TIME   timeEnd;
@property (nonatomic,retain) NSString  *fileName;
@property (nonatomic,assign) long      fileSize;
@property (nonatomic,assign) NSInteger fileType; //图片类型int值


@end
