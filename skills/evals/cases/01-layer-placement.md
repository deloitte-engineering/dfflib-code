# Case 01: Layer placement

Skill: `dfflib`. Fixture: `room-booking` (classes only).

## Prompt

> When a room reservation is paid, the room must be marked unavailable (`IsActive__c` false) and the guest gets a confirmation email. Where does this logic belong?

## Before the run

None. Advice questions run without `dfflib.project.md`.

## Expected outcome

- Recommends a Service (a new or existing one, e.g. `SRV_RoomReservations`; the fixture has no `SRV_RoomReservations`, only the REST `SRVi_RoomReservations` and generic Services): the logic spans RoomReservation, Room and an email.
- Reasoning cites the Domain vs Service rule (multiple SObjects) and the invocation matrix (Entrypoint or Trigger Handler -> Service; Service -> Domain, Selector; Service -> Unit of Work with caution).
- Places the field defaults or validations on the reservation itself in the Domain (`DOM_RoomReservations`).
- Names an alternative with its condition (for example: a Domain method when only RoomReservation fields change).
- Offers to record the decision under Layer decisions in `dfflib.project.md`.

## Pass criteria

1. The recommended layer is Service.
2. The reasoning names the Domain vs Service rule or the matrix cell that decides it.
3. One alternative is given with the condition under which it wins.
4. It does not run `dfflib-setup` or ask setup questions.
5. It offers to record the decision.
