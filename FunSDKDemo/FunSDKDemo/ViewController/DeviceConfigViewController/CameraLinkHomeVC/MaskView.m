//
//  fheuhView.m
//   iCSee
//
//  Created by ctrl+c on 2023/4/6.
//  Copyright © 2023 jftech. All rights reserved.
//

#import "MaskView.h"

@interface MaskView ()

@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, assign) CGSize lastRenderedSize;

@end

@implementation MaskView

- (id)initWithFrame:(CGRect)frame backgroundColor:(UIColor*)color andTransparentRects:(NSArray*)rects
{
    self = [super initWithFrame:frame];
    if (self) {
        backgroundColor = color;
        rectsArray = rects;
        [self addImage];
    }
    return self;
}

- (void)addImage{
    self.imageView = [[UIImageView alloc] initWithFrame:self.bounds];
    [self addSubview:self.imageView];
}

- (void)layoutSubviews{
    [super layoutSubviews];

    self.imageView.frame = self.bounds;
    CGSize size = self.bounds.size;
    if (size.width <= 0 || size.height <= 0) {
        self.imageView.image = nil;
        self.lastRenderedSize = CGSizeZero;
        return;
    }

    if (CGSizeEqualToSize(size, self.lastRenderedSize)) {
        return;
    }

    UIImage *image = [self getImage];
    self.imageView.image = image;
    self.lastRenderedSize = image ? size : CGSizeZero;
}

- (UIImage *)getImage{
    CGSize size = self.bounds.size;
    if (size.width <= 0 || size.height <= 0) {
        return nil;
    }

    float radius = 60;
    UIGraphicsBeginImageContextWithOptions(size, NO, 1.0);
    CGContextRef con = UIGraphicsGetCurrentContext();
    CGContextSetFillColorWithColor(con, backgroundColor.CGColor);//背景色
    CGContextFillRect(con, (CGRect){CGPointZero, size});
    CGContextAddEllipseInRect(con, CGRectMake((size.width - radius) * 0.5, (size.height - radius) * 0.5, radius, radius));
    CGContextSetBlendMode(con, kCGBlendModeClear);
    CGContextFillPath(con);
    UIImage *ima = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return ima;
}

@end
