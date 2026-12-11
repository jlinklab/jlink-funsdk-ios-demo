//
//  PictureDownloadViewController.h
//  FunSDKDemo
//
//
/**
 *下载显示选择文件的小缩略图和原图片
 *
 *****/
#import <UIKit/UIKit.h>
#import "PictureInfo.h"

@interface PictureDownloadViewController : UIViewController

#pragma mark - 开始下载设备图片
- (void)startDownloadPicture:(PictureInfo*)pictureInfo;
@end
