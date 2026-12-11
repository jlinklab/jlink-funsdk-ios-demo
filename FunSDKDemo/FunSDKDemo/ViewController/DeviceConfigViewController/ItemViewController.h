//
//  ItemViewController.h
//  FunSDKDemo
//
//

#import <UIKit/UIKit.h>

@interface ItemViewController : UIViewController

@property (nonatomic, copy) void (^itemSelectStringBlock)(NSString *encodeStr); //字符串回调
@property (nonatomic, copy) void (^itemSelectIndexBlock)(int index); //index回调

- (void)setValueArray:(NSMutableArray *)array; //设置当前界面需要显示的内容
@end
