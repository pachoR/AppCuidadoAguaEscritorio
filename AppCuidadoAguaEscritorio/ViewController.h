//
//  ViewController.h
//  AppCuidadoAguaEscritorio
//
//  Created by Alejandro Francisco Ruiz Guerrero on 29/10/25.
//

#import <Cocoa/Cocoa.h>

@interface ViewController : NSViewController

@property (weak) IBOutlet NSTextField *gastoActualLabel;
@property (weak) IBOutlet NSDatePicker *datePicker;
@property (weak) IBOutlet NSTextField *inputLabels;
- (IBAction)añadir:(id)sender;
@property (weak) IBOutlet NSButton *addLitters;
@property (weak) IBOutlet NSTextField *statusLabel;
@property (weak) IBOutlet NSImageView *statusImage;
@property (weak) IBOutlet NSStepper *stepper;

- (IBAction)stepperValueChanged:(id)sender;
- (IBAction)datePickerChanged:(id)sender;
@end

