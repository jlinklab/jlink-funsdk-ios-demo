#import <Foundation/Foundation.h>

typedef void(^GetDevAovPowerModeParamCallBack)(int result);
typedef void(^SetDevAovPowerModeParamCallBack)(int result);

NS_ASSUME_NONNULL_BEGIN

@interface DevAovPowerModeParamManager : NSObject

@property (nonatomic, copy) GetDevAovPowerModeParamCallBack getDevAovPowerModeParamCallBack;
@property (nonatomic, copy) SetDevAovPowerModeParamCallBack setDevAovPowerModeParamCallBack;

- (void)requestDevAovPowerModeParamWithDevice:(NSString *)devID completed:(GetDevAovPowerModeParamCallBack)completion;
- (void)requestSaveDevAovPowerModeParamCompleted:(SetDevAovPowerModeParamCallBack)completion;

- (BOOL)enable;
- (void)setEnable:(BOOL)enable;
- (int)batteryThreshold;
- (void)setBatteryThreshold:(int)batteryThreshold;

@end

NS_ASSUME_NONNULL_END
