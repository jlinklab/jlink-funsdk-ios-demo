//
//  JFMusicTableViewCell.h
//   iCSee
//
//  Created by kevin on 2024/9/19.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class JFMusicTableViewCell;

@protocol CustomEventCellDelegate <NSObject>
- (void)customEventCell:(JFMusicTableViewCell *)cell didChangeState:(BOOL)isCheck;
@end
@interface JFMusicTableViewCell : UITableViewCell
@property (nonatomic, strong) UIImageView *playIconImageView;
@property (nonatomic, strong) UILabel *musicNameLabel;
@property (nonatomic, strong) UIButton *checkboxButton;
@property (nonatomic, assign) int playingIndex;
@property (nonatomic, weak) id<CustomEventCellDelegate> delegate;

@property (nonatomic, strong) NSDictionary *dicInfo;
@end

NS_ASSUME_NONNULL_END
