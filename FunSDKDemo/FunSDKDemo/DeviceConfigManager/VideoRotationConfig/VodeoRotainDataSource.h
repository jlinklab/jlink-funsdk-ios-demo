//
//  VodeoRotainDataSource.h
//  FunSDKDemo
//
//

#import <Foundation/Foundation.h>

@interface VodeoRotainDataSource : NSObject


#pragma mark - 获取开关字符串
-(NSString *)getEnableString:(BOOL)enable;
#pragma mark  获取开关BOOL值
-(BOOL)getEnableBool:(NSString *)enableStr;
@end
