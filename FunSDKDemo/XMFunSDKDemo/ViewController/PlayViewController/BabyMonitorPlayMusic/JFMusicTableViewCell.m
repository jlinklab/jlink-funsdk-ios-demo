//
//  JFMusicTableViewCell.m
//   iCSee
//
//  Created by kevin on 2024/9/19.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import "JFMusicTableViewCell.h"

@implementation JFMusicTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}
// 初始化
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupUI];
    }
    return self;
}

// 配置 UI 元素
- (void)setupUI {
    // 左侧播放图标
    self.playIconImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"player_icon_playing"]];
    [self.contentView addSubview:self.playIconImageView];
    [self.playIconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.centerY.mas_equalTo(self.contentView.mas_centerY);
        make.width.mas_equalTo(10);
        make.height.mas_equalTo(10);
    }];
    
    // 右侧复选框按钮
    self.checkboxButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.checkboxButton setImage:[UIImage imageNamed:@"SM_check_off"] forState:UIControlStateNormal];
    [self.checkboxButton setImage:[UIImage imageNamed:@"SM_check_on"] forState:UIControlStateSelected];
    [self.checkboxButton addTarget:self action:@selector(toggleCheckbox:) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.checkboxButton];
    [self.checkboxButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(0);
        make.centerY.mas_equalTo(self.contentView.mas_centerY);
        make.width.mas_equalTo(70);
        make.height.mas_equalTo(50);
    }];
    // 中间音乐名称标签
    self.musicNameLabel = [[UILabel alloc] init];
    self.musicNameLabel.font = [UIFont systemFontOfSize:15];
    self.musicNameLabel.numberOfLines = 0;

    self.musicNameLabel.textColor = UIColorFromHex(0x5C5C5C);
    [self.contentView addSubview:self.musicNameLabel];
    [self.musicNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.playIconImageView.mas_right).mas_offset(10);
        make.centerY.mas_equalTo(self.contentView.mas_centerY);
        make.right.mas_equalTo(self.checkboxButton.mas_left).mas_offset(-10);
    }];
   
}
-(void)setDicInfo:(NSDictionary *)dicInfo {
    _dicInfo = dicInfo;
    self.musicNameLabel.text = [dicInfo objectForKey:@"Name"];
    if ([[dicInfo objectForKey:@"Select"] intValue] == 0) {
        self.checkboxButton.selected = NO;
    } else {
        self.checkboxButton.selected = YES;
    }
    
    if ([[dicInfo objectForKey:@"Index"] intValue] == self.playingIndex) {
        self.playIconImageView.hidden = NO;
        self.musicNameLabel.textColor = GlobalMainColor;
        [self.playIconImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.centerY.mas_equalTo(self.contentView.mas_centerY);
            make.width.mas_equalTo(10);
            make.height.mas_equalTo(10);
        }];
        [self.musicNameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.playIconImageView.mas_right).mas_offset(10);
            make.centerY.mas_equalTo(self.contentView.mas_centerY);
            make.right.mas_equalTo(self.checkboxButton.mas_left).mas_offset(-10);
        }];
        self.contentView.backgroundColor = UIColorFromHex(0xF9F9FA);
    } else {
        self.playIconImageView.hidden = YES;
        self.musicNameLabel.textColor = UIColorFromHex(0x5C5C5C);
        [self.playIconImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.centerY.mas_equalTo(self.contentView.mas_centerY);
            make.width.mas_equalTo(10);
            make.height.mas_equalTo(10);
        }];
        [self.musicNameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
            make.centerY.mas_equalTo(self.contentView.mas_centerY);
            make.right.mas_equalTo(self.checkboxButton.mas_left).mas_offset(-10);
        }];
        self.contentView.backgroundColor = [UIColor whiteColor];

    }
}

//
- (void)toggleCheckbox:(UIButton *)sender {
    sender.selected = !sender.selected;
    if ([self.delegate respondsToSelector:@selector(customEventCell:didChangeState:)]) {
        [self.delegate customEventCell:self didChangeState:sender.selected];
    }
}
@end
