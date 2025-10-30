//
//  ViewController.h
//  AppCuidadoAguaEscritorio
//
//  Created by Alejandro Francisco Ruiz Guerrero on 29/10/25.
//

#import <Cocoa/Cocoa.h>

@interface ViewController : NSViewController

@property (weak) IBOutlet NSDatePicker *datePicker;
@property (weak) IBOutlet NSTextField *inputLabels;
- (IBAction)stepper:(id)sender;
@property (weak) IBOutlet NSButton *addLitters;

@end

