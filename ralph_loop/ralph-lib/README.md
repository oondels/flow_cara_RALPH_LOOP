# Ralph Loop Control Library

This directory contains modular bash functions for managing the Ralph autonomous loop.

## Files

- **loop_control.sh**: State management functions for the Ralph loop

## Functions

### init_loop_state()
Initializes the loop state file with default values.

### save_loop_state(loop_num)
Saves the current iteration number to the state file.
- **Parameters**: loop_num - current iteration number

### get_current_loop()
Returns the current loop iteration from the state file.
- **Returns**: iteration number or 0 if no state exists

### show_loop_summary()
Displays a formatted summary of the loop execution with start/end times and iteration counts.

## Dependencies

- **Required**: bash
- **Optional**: jq (for better JSON handling, has fallback to grep/sed)

## Usage

```bash
source ralph-lib/loop_control.sh
init_loop_state
save_loop_state 1
current=$(get_current_loop)
show_loop_summary
```
