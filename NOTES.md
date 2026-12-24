# StageSeat: Notes

A concert seat booking app built with Flutter and Riverpod. You pick up to 6 of
2,880 seats while other buyers are taking them: Event → Seat map → Checkout →
Ticket. All data comes from the local JSON file.

## Seat map rendering
Seats are drawn on a canvas (`CustomPainter`), not built as widgets. Seats of
one colour are drawn in one call. Selection and queue animations have their own
layers, so they don't redraw the venue. A tap only checks seats near the finger.
When zoomed out, the first tap zooms in.

**Rejected:** one widget per seat. Taps and animation would be easier, but
thousands of widgets are costly to build and lay out.

## Seat conflict
Selecting a seat does not reserve it. If it sells, it leaves your selection, the
total updates, and a sheet tells you. You can take the closest free seat (same
tier and section preferred) or choose yourself. The bolt button forces this for
demos.

## Signature moment: wait in line
A seat with an amber clock is held by another buyer. Tap it to see the price and
both outcomes, then join the line. If the holder lets go, the seat is yours to
confirm. If they buy it, you pay nothing and get another suggestion.

**Simulated:** there is no server or second user. In Floor C row 1, seat 8 is
always released (green) and seat 11 is always bought (red).

## Architecture
```
lib/
├─ main.dart, app.dart
├─ data/          venue_loader
├─ domain/        seat, venue, pricing, selection_rules,
│                 queue_rules, seat_suggester, demo_seats
├─ state/         venue_controller (live sales, holds), booking_controller
└─ presentation/  theme
   ├─ event/      event_page, stage_art
   ├─ seat_map/   seat_map_page, seat_map_view, seat_painter,
   │              spatial_index, order_summary, conflict_sheet,
   │              held_seat_card
   └─ checkout/   checkout_page, ticket_view
test/             pricing, selection, queue, order_summary (widget)
```

## Testing
Checked in profile mode on a Mi A3; the recording shows some brief frame spikes
on screen changes. I have no tablet, so I checked the side-by-side layout by
lowering the phone's screen density.

## AI tools
I used Claude to plan the design and architecture and to write the code and
these notes. I set up the project, added the code, ran the tests, tried the app
and reported bugs. The wait-in-line idea and fixed demo seats were my decisions.