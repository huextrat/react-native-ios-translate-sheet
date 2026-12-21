#ifdef RCT_NEW_ARCH_ENABLED
#import "IOSTranslateSheetView.h"
#import <React/RCTConvert.h>
#import <React/RCTFabricComponentsPlugins.h>
#import <React/UIView+React.h>

// CocoaPods builds the Swift and Objective-C++ sources in one module and generates
// IOSTranslateSheet-Swift.h. Swift Package Manager cannot mix languages in a target, so
// Package.swift builds the Swift sources in a separate target whose generated header is
// not visible here: under SWIFT_PACKAGE the class is declared by hand instead.
// Keep this declaration in sync with the @objc members of IOSTranslateSheetProvider.swift.
#if SWIFT_PACKAGE
NS_ASSUME_NONNULL_BEGIN

@interface IOSTranslateSheetProvider : UIView
@property (nonatomic, copy) NSString *text;
@property (nonatomic) BOOL isPresented;
@property (nonatomic) BOOL hasReplacementAction;
@property (nonatomic, strong) NSNumber *translateAnchorPointX;
@property (nonatomic, strong) NSNumber *translateAnchorPointY;
@property (nonatomic, copy, nullable) void (^onHide)(NSDictionary<NSString *, id> *);
@property (nonatomic, copy, nullable) void (^onReplacementAction)(NSDictionary<NSString *, id> *);
@property (nonatomic, copy, nullable) void (^onHostingControllerCreated)(UIViewController *);
@end

NS_ASSUME_NONNULL_END
#elif __has_include("IOSTranslateSheet/IOSTranslateSheet-Swift.h")
#import "IOSTranslateSheet/IOSTranslateSheet-Swift.h"
#else
#import "IOSTranslateSheet-Swift.h"
#endif

#import "generated/ReactCodegen/RNIOSTranslateSheetViewSpec/ComponentDescriptors.h"
#import "generated/ReactCodegen/RNIOSTranslateSheetViewSpec/EventEmitters.h"
#import "generated/ReactCodegen/RNIOSTranslateSheetViewSpec/Props.h"
#import "generated/ReactCodegen/RNIOSTranslateSheetViewSpec/RCTComponentViewHelpers.h"

using namespace facebook::react;

@interface IOSTranslateSheetView () <RCTIOSTranslateSheetViewViewProtocol>
@end

@implementation IOSTranslateSheetView {
    IOSTranslateSheetProvider *_view;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
    return concreteComponentDescriptorProvider<IOSTranslateSheetViewComponentDescriptor>();
}

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        static const auto defaultProps = std::make_shared<const IOSTranslateSheetViewProps>();
        _props = defaultProps;
        _view = [[IOSTranslateSheetProvider alloc] init];
        
        __weak __typeof__(self) weakSelf = self;
        __weak IOSTranslateSheetProvider *weakView = _view;
        _view.onHostingControllerCreated = ^(UIViewController *controller) {
            [weakView reactAddControllerToClosestParent:controller];
        };

        _view.onHide = ^(NSDictionary *_) {
            __typeof__(self) strongSelf = weakSelf;
            if (strongSelf && strongSelf->_eventEmitter) {
                std::dynamic_pointer_cast<const IOSTranslateSheetViewEventEmitter>(strongSelf->_eventEmitter)
                    ->onHide({});
            }
        };

        _view.onReplacementAction = ^(NSDictionary *text) {
            __typeof__(self) strongSelf = weakSelf;
            if (strongSelf && strongSelf->_eventEmitter) {
                std::dynamic_pointer_cast<const IOSTranslateSheetViewEventEmitter>(strongSelf->_eventEmitter)
                    ->onReplacementAction({.text = [text[@"text"] UTF8String]});
            }
        };

        self.contentView = _view;
    }
    return self;
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
    const auto &oldViewProps = *std::static_pointer_cast<const IOSTranslateSheetViewProps>(_props);
    const auto &newViewProps = *std::static_pointer_cast<const IOSTranslateSheetViewProps>(props);

    if (oldViewProps.text != newViewProps.text) {
        _view.text = [[NSString alloc] initWithUTF8String:newViewProps.text.c_str()];
    }
    if (oldViewProps.isPresented != newViewProps.isPresented) {
        _view.isPresented = newViewProps.isPresented;
    }
    if (oldViewProps.hasReplacementAction != newViewProps.hasReplacementAction) {
        _view.hasReplacementAction = newViewProps.hasReplacementAction;
    }
    if (oldViewProps.translateAnchorPointX != newViewProps.translateAnchorPointX) {
        _view.translateAnchorPointX = @(newViewProps.translateAnchorPointX);
    }
    if (oldViewProps.translateAnchorPointY != newViewProps.translateAnchorPointY) {
        _view.translateAnchorPointY = @(newViewProps.translateAnchorPointY);
    }

    [super updateProps:props oldProps:oldProps];
}

@end

Class<RCTComponentViewProtocol> IOSTranslateSheetViewCls(void)
{
    return IOSTranslateSheetView.class;
}
#endif
