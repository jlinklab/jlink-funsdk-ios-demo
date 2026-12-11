//
//  LinkWallSwitchCell.h
//  XWorld_General
//
//  Created by SaturdayNight on 2018/10/22.
//  Copyright © 2018年 jftech. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "WallSwitchView.h"
#import "SensorDeviceModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface LinkWallSwitchCell : UITableViewCell

@property (nonatomic, copy) void (^longPressAction)(LinkWallSwitchCell *cell);
@property (nonatomic,copy) void (^WallSwitchClickedAction)(NSInteger index,BOOL selected);

@property (nonatomic, copy) WallSwitchView *wallSwitchView;

- (void)configureCellWithModel:(SensorDeviceModel *)linkDev;

@end

NS_ASSUME_NONNULL_END
