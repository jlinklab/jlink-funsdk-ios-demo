//
//  DownloadViewController.h
//  FunSDKDemo
//
//
/**
 *录像下载
 *
 *****/
#import <UIKit/UIKit.h>
#import "RecordInfo.h"

@interface DownloadViewController : UIViewController
{
    NSString *thumbPath;
}
- (void)startDownloadRecord:(RecordInfo*)recordInfo;
@end
