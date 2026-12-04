# Library Database Management System

A SQL Server database for running a community library: members, books and other items, loans, fines, and events.

**Course:** IST 659 Data Administration Concepts and Database Management, Syracuse University
**Team:** Ashley Rauch, Zeek Moore, Cheikh Fall, Anthony Thomas
**Tools:** Microsoft SQL Server (T-SQL), Microsoft Power Apps, Excel

---

## The problem

Many libraries still run on manual or outdated systems. That leads to:

- Wrong or inconsistent fines
- Not knowing which books are actually on the shelf
- Slow inventory checks
- Miscommunication between staff and members

We set out to design a database that handles the day-to-day work automatically and gives members a clear view of their own account.

## What the database does

| Problem | How the database handles it |
|---|---|
| Not knowing what's available | A trigger updates each copy's status to *On Loan* or *Available* when it's checked out or returned |
| Slow inventory checks | Each physical copy of an item is tracked on its own, separate from the title |
| Events filling up | A trigger lowers an event's open spots each time someone registers |
| Miscommunication | Members can see their loans, due dates, and fines through the app |

## How we built it

1. **Data requirements.** Listed every piece of data the library needs to track.
2. **Conceptual model.** Mapped the main things (members, items, loans, events) and how they connect.
3. **Logical model.** Turned that into 10 tables with keys and relationships.
4. **SQL script.** One script that tears down and rebuilds the whole database, loads sample data, and adds the triggers.
5. **User stories and app screens.** Wrote what members, staff, and instructors need to do, then built Power Apps screens for them.

![Logical model](models/logical_model.png)

### Tables

`members` · `resources` · `item_copies` · `categories` · `resources_categories` · `borrows` · `fines` · `instructors` · `events` · `registrations`

## My role

- Drafted the project proposal
- Created the conceptual model and edited the logical model
- Wrote the sample-data and trigger sections of the SQL script
- Wrote the user stories
- Set up team meetings and kept track of due dates

## What I learned

- **Plan before you build.** Going from requirements to conceptual model to logical model made the SQL much easier to write.
- **Triggers turn a database from storage into a tool.** Small pieces of logic can take over work staff would otherwise do by hand.
- **Know the domain.** We also drafted a trigger to calculate overdue fines automatically, but left it out of the final version. We didn't understand real library fine rules well enough to get the structure right. Next time I'd talk to library staff first.

## What I'd do next

- Finish the automatic fines trigger with input from real library staff
- Add privacy protections for member data (email, phone, date of birth)
- Add reports for staff, like most-borrowed items and overdue trends

## Files

| File | What it is |
|---|---|
| `sql/library_db.sql` | Full build script: tables, sample data, triggers |
| `models/conceptual_model.png` | Conceptual data model |
| `models/logical_model.png` | Logical data model |
| `docs/data_requirements.xlsx` | Data requirements |
| `docs/user_interface.pdf` | Power Apps screens |
| `docs/final_presentation.pptx` | Final slide deck |

To run it, open `sql/library_db.sql` in SQL Server Management Studio or Azure Data Studio and execute. It creates `library_db` if it doesn't exist.
