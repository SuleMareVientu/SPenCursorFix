# S Pen Input Device Configuration for Galaxy Tab S8
# Classifies sec_e-pen as an on-screen digitizer touchScreen.
# This prevents Android InputReader from assigning DeviceType: POINTER,
# routing stylus events directly to StylusPointerController and eliminating
# the initial mouse arrow cursor flash on hover and touch contact.

touch.deviceType = touchScreen
touch.orientationAware = 1
