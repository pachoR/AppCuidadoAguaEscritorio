#import <Cocoa/Cocoa.h>
#import <Charts/Charts-Swift.h>

NS_ASSUME_NONNULL_BEGIN

@interface ViewStats : NSViewController

@property (weak) IBOutlet BarChartView *chartView;
@property (weak) IBOutlet NSSegmentedControl *periodSegment;
- (IBAction)semanalMensualSegment:(id)sender;

@end

NS_ASSUME_NONNULL_END
