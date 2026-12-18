//
//  SIMASFunction.m
//  objectivismas
//
//  Created by Xander Gomez on 9/6/26.
//  Copyright © 2026 Xander Gomez. All rights reserved.
//
//  why don't you ask the kids at tiananmen square?
//  was fashion the reason why they were there?
//  THEY DISGUISE IT, HYPNOTISE IT
//  TELEVISION, MADE YOU BUY IT
//  i'm just sitting in my car and
//  waiting for my--
//  she's scared that i will take her away from there
//  dreams and her country left with no one there
//  MEZMERIZE THE SIMPLE MINDED
//  PROPOGANDA LEAVES US BLINDED
//  i'm just sitting in my car and
//  waiting for my damn chipotle burrito or something idk i'm tired as fuck man gimme a break
//
//  system of a down - hypnotize

#import "SIMASFunction.h"
#import "SIMASRuntime.h"

@implementation SIMASFunction
- (void)reg:(NSArray*)args withException:(SIMASException**)ex {
    SIMASProgram *program = [SIMASRuntime currentProgram];
    NSString *name = [args objectAtIndex:0];
    if ((*ex = [SIMASRuntime validateName:name])) return;
    if ([program->functions objectForKey:name]) { *ex = [SIMASException makeWithException:@"DuplicateName" andReason:[NSString stringWithFormat:@"Function %@ already exists.", name]]; return; }
    self->argumentCount = (int)[[args objectAtIndex:1] intValue] < 0 ? 0 : (int)[[args objectAtIndex:1] intValue];
    self->name = [name copy];
    [program->functions setObject:self forKey:self->name];
}

- (void)end {
    [SIMASRuntime currentProgram]->programCounter = (int)self->location.location;
}

+ (void)returnFunction:(NSArray*)args {
    id block = getStackFrame();
    while (![[block block] isKindOfClass:[SIMASFunction class]] && block) {
        block = [block parent];
        [(NSMutableArray*)getCurrentStack() removeLastObject];
    }
    if (block) [(SIMASFunction*)[block block] ret:args];
    else [SIMASRuntime throwException:@"IllegalReturn" withReason:@"A return call was made outside of a function. Return calls MUST be made inside functions."];
}

- (void)ret:(NSArray*)args {
    SIMASProgram *program = [SIMASRuntime currentProgram];
    SIMASVariable *newVar = nil;
    if ([args count] == 2) {
        newVar = [SIMASVariable new];
        NSString *type = [[args objectAtIndex:0] lowercaseString];
        if ([type isEqualToString:@"v"]) [newVar setData:[[[[SIMASVariable findVariable:[args objectAtIndex:1]] data] copy] autorelease]];
        else {
            if (![[SIMASRuntime runtime]->registeredTypes objectForKey:type]) { [SIMASRuntime throwException:@"NonexistentType" withReason:[NSString stringWithFormat:@"Type %@ does not exist, thus cannot be used to convert.", type]]; [newVar release]; return; }
            [newVar setData:[[[SIMASRuntime runtime]->registeredTypes objectForKey:type] fromString:[args objectAtIndex:1]]];
        }
        if (![newVar data]) {
            [newVar release];
            newVar = nil;
        }
    }
    program->programCounter = [[((SIMASStackFrame*)getStackFrame())->info objectForKey:@"returnTo"] intValue];
    [program->stack removeLastObject];
    if (newVar) {
        NSString *name = [NSString stringWithFormat:@"$%@", self->name];
        [getStackFrame() deleteVariable:name];
        [getStackFrame() addVariable:newVar forName:name];
        [newVar release];
    }
}

- (void)doThings:(NSArray*)args {
    [SIMASRuntime currentProgram]->programCounter += (int)self->location.length;
}

+ (int)argumentMin { return 2; }
+ (int)argumentMax { return 2; }
+ (BOOL)canBeNested { return NO; }
+ (NSString*)identifier { return @"fun"; }

+ (BOOL)usesBlacklist { return NO; }
+ (void)jump:(NSArray*)args {
    NSString *name = [args objectAtIndex:0];
    SIMASProgram *program = [SIMASRuntime currentProgram];
    SIMASFunction *theFunc = nil;
    if (!(theFunc = [program->functions objectForKey:name])) { [SIMASRuntime throwException:@"IllegalFunction" withReason:[NSString stringWithFormat:@"Function %@ does not exist.", name]]; return; }
    if ([args count] != 1 + (theFunc->argumentCount * 2)) {
        [SIMASRuntime throwException:@"IllegalArgumentCount" withReason:[NSString stringWithFormat:@"An improper number of arguments was passed to call to function %@ (expected %d, recieved %d)", name, 1 + (theFunc->argumentCount * 2), (int)[args count]]];
        return;
    }
    NSMutableArray *newArgs = [[NSMutableArray new] autorelease];
    for (int i = 0; i < theFunc->argumentCount; i++) {
        NSString *typeString = [[args objectAtIndex:i * 2 + 1] lowercaseString];
        NSString *nameString = [args objectAtIndex:i * 2 + 2];
        SIMASVariable *newVar = [[SIMASVariable new] autorelease];
        if ([typeString isEqualToString:@"v"]) {
            [newVar setData:[[[[SIMASVariable findVariable:nameString] data] copy] autorelease]];
            [newArgs addObject:newVar];
        } else if ([typeString isEqualToString:@"p"]) {
            [newArgs addObject:[[SIMASVariable findVariable:nameString] makePointer]];
        } else {
            if (![[SIMASRuntime runtime]->registeredTypes objectForKey:typeString]) { [newArgs release]; [SIMASRuntime throwException:@"NonexistentType" withReason:[NSString stringWithFormat:@"Type %@ does not exist, thus cannot be used to convert.", typeString]]; return; }
            [newVar setData:[[[SIMASRuntime runtime]->registeredTypes objectForKey:typeString] fromString:nameString]];
            [newArgs addObject:newVar];
        }
    }
    id newStack = [SIMASStackFrame makeStack];
    [program->stack addObject:newStack];
    SIMASStackFrame *frame = [SIMASStackFrame stackFrame:theFunc];
    [frame addToStack];
    for (int i = 0, count = (int)[newArgs count]; i < count; i++) [frame addVariable:[newArgs objectAtIndex:i] forName:[NSString stringWithFormat:@"$%d", i + 1]];
    [frame->info setObject:[NSNumber numberWithInt:program->programCounter] forKey:@"returnTo"];
    program->programCounter = (int)theFunc->location.location;
}

- (void)dealloc {
    [self->name release];
    [super dealloc];
}
@end
