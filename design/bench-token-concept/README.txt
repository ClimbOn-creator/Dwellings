BENCH TOKEN + LOCATION DEMONSTRATION — CONCEPT REV A

STATUS
Nonfunctional visual concept and browser simulation. No native Altium
SchDoc/PcbDoc, electrical schematic, netlist, footprints, firmware, Gerbers,
or manufacturing files are supplied. Nothing here is ready to fabricate.

OPEN THE DEMO
Open demo.html in a browser. No installation or internet connection required.
The controls simulate a token being presented, power loss, and receipt of a
location update. They do not read a glove, NFC tag, GPS receiver, or phone.
No coordinates are collected, stored, or transmitted.

CONCEPT
A tabletop educational display shows a green LED when a simulated token is
present. Removing the token or switching off simulated power extinguishes it.
Restoring power clears the token state and requires a new presentation.
A separate display illustrates a tracker's last received location and age.
Token indication and tracking are independent demonstrations.

VISUAL DESIGN
board-concept.svg shows an illustrative 100 x 70 mm desktop display outline.
Dimensions express the mockup's appearance, not a validated electrical layout.
The drawing has no traces, copper, holes, electrical connectors, or footprints.
Its zones are labels for discussion and are not component placement guidance.
The token is represented by a passive wearable patch, not mating contacts.

ALTIUM HANDOFF BOUNDARY
The SVG can serve as a visual reference for an electronics designer; it is not
an importable Altium electrical design. Any future generic educational PCB
would need separate schematic capture, verified symbols and footprints,
electrical checks, layout, manufacturing review, and prototype testing.
This concept supplies no firearm connection, actuator interface, or trigger
control. It makes no claim of security, authentication strength, or suitability
as a safety interlock.

TRACKING REQUIREMENTS FOR A SEPARATE STORAGE-CASE TRACKER
1. Distinguish determining a position from sending it to a phone.
2. Show last update time, location uncertainty, and loss of connection.
3. Never present an old position as a live position.
4. Treat nearby finding and remote tracking as separate requirements.
5. Do not promise a two-metre radius in all environments.
6. Decide battery runtime and reporting frequency before selecting hardware.

GPS.gov reports typical smartphone accuracy of about 4.9 m under open sky,
with performance affected by blockage and receiver/environmental conditions:
https://prod-01-alb-www-gps.woc.noaa.gov/gps-accuracy
NIST overview:
https://www.nist.gov/how-do-you-measure-it/how-do-you-measure-your-location-using-gps

DEMO REVIEW CHECKS
- Initial state: power on, token absent, green indicator off.
- Present token: green indicator on; remove token: indicator off.
- Power off: all indicators off, token control disabled, token state cleared.
- Power on again: indicator remains off until a new presentation.
- Simulate location: illustrative coordinates, uncertainty, and update age appear.
- Clear location: display returns to no update received.
- Turning display power off prevents new simulated location updates.
- All buttons work from keyboard; status changes use an accessible live region.
