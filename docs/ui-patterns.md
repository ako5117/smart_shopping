# UI patterns and polish

A running list of interface patterns and polish tips: what's used, where, and what's kept for later. New tips go here as they come in, so the apps grow one considered piece at a time instead of collecting effects.

## Rules for adding motion

- **Each pattern does a job.** It confirms an action, shows progress, explains a change, or prevents a mistake. Decoration alone doesn't qualify.
- **One vocabulary.** The same few durations and easings everywhere:
  - quick feedback 120–180 ms;
  - moves and collapses 220–300 ms;
  - eased with `cubic-bezier(.2, .8, .2, 1)`.
- **Respect "reduce motion".** Both customer apps turn animation off when the phone asks (`prefers-reduced-motion`). Code never waits on an animation to finish, so everything still works without it.
- **Fast first.** Nothing may slow a task down to animate (see Doherty threshold below).
- **One at a time.** Don't stack several effects on one element or one moment. When in doubt, leave it out.

## In use

| Pattern | Where | What it's for |
|---|---|---|
| **Checkmark draw** | Scan & Go receipt (PAID); online shop order page when payment is confirmed | The moment money has gone through is the one to make unmistakable |
| **Button to progress** | Pay buttons in both apps | Shows the request is on its way, and stops a second tap from sending a second M-Pesa prompt |
| **Delete collapse** | Scan & Go basket, online shop cart and checkout lines, when a quantity goes to 0 | The line folds away instead of vanishing, so the shopper sees what went |
| **Number odometer** | Basket and cart totals | Digits roll when the total changes, so the change is noticed without a banner |
| **Skeleton handoff** | Online shop product grid, first load | Grey tiles in the products' shape, replaced in place when the catalogue arrives: no jump, no blank page |
| **Tap pill glide** | Online shop bottom tabs | A pill slides to the tab you tapped, so it's clear where you are |
| **Toggle squash** | Online shop "Use my points" switch | The knob stretches while pressed, like a real switch |
| **Hold to confirm** | Online shop "Delete account" | Replaces a pop-up "Are you sure?": hold for 1.5 seconds while the button fills. It can't be done by accident, and letting go cancels |

## Good candidates for later

| Pattern | Where it could fit |
|---|---|
| **Toast stack** | Online shop: several "added" toasts in a row (Buy again) could stack instead of replacing each other |
| **Swipe actions** | Basket and cart lines: swipe left to remove. Needs care: an accidental swipe is worse than a tap on −. A good fit for the rider app's job list |
| **Crossfade icon with blur** | The language button (SW/EN), copy buttons, play/pause, any icon that swaps |
| **Search expand** | Dashboard header search, if one is added. The shop's search is already full width |
| **Origin-aware menu** | Dashboard row menus (⋯) that open from where they're tapped |
| **Pause to confirm** | Scan & Go "Start a new basket" after paying, or any "undo-able for 5 seconds" action |
| **Stage the focus** | Checkout: dim everything but the pay step while the M-Pesa prompt is out |
| **Reveal with masks** | Scan & Go receipt pass, or a first-visit introduction |
| **Text decode** | The order code on the pass as it appears (letters settling into place). Fun, but only once, never on reload |
| **Number odometer, more places** | Points balance, dashboard "Today" totals |
| **Dark mode swipe** | A manual light/dark switch if customers ask (both apps follow the phone's setting today) |
| **Rubber band past edge** | Custom scrollers such as the category chips. Phones already do this on normal scrolling |
| **Carousel depth** | Product photos, if products get more than one photo |
| **Drag list** | Dashboard: re-order shelf zones or categories |
| **Avatar fan-out** | Dashboard: who's on shift (riders), staff on a report |
| **Velocity tilt** | Product cards on desktop. Low value on phones |

## Not a fit for now

| Pattern | Why |
|---|---|
| **Magnetic button** | Needs a mouse pointer; the customer apps are used on phones. Could suit the dashboard on desktop, but adds little there |

## Principles

- **Fitts's law: big, near targets.**
  - Pay and checkout sit in a full-width bar at the bottom, in thumb reach.
  - Quantity buttons are 32 px or more.
  - Keep new buttons at least 44 px tall on phones.
- **Hick's law: fewer choices, faster decisions.**
  - Checkout shows one payment method at a time.
  - Delivery offers two tiers.
  - The language button is one tap.
  - Resist adding options to the main flow; put them a step away.
- **Doherty threshold: answer in under 400 ms.**
  - Adding to the basket updates at once; the server is checked after.
  - Payment shows progress immediately (button to progress).
  - The product grid shows skeletons instead of nothing.
  - Animations stay under 300 ms so they never hold anyone up.
- **Frequency of use: the most-used thing gets the best spot.**
  - Scan & Go opens on scanning.
  - The shop opens on products, with the cart bar always visible.
  - Rare actions (delete account, report a problem) live further down.

## Polish checklist

From "17 design polish tips (before you publish)".

| # | Tip | Status |
|---|---|---|
| 1 | Fewer alignment lines | Cards and lists share one left edge in both apps. Keep checking new screens |
| 2 | Meta tags + preview image | Added: description and Open Graph title and description on both customer pages. **Preview image to do:** it needs a designed image and the store's public address |
| 3 | 24 fps or more | Animations use transform and opacity only, so they stay smooth on cheap phones |
| 4 | All shades the same hue | Both apps build their greens from one hue; warnings and errors have their own |
| 5 | Buttons on one line | Checked in both languages at phone width: no button label wraps. The one exception is on purpose: the shop's "Delivery or collect?" banner is a tappable card whose description line may take two lines. Kiswahili labels run longer, so watch new buttons |
| 6 | Eased gradients | The pass and hero gradients are two close stops of one hue; no harsh bands. Use eased stops for any new large gradient |
| 7 | Slashed zeros in codes | Added to order codes, delivery codes and M-Pesa references, so 0 and O can't be mixed up |
| 8 | Fade overlaps as a group | Sheets and their dimmed background fade together; keep it that way for new overlays |
| 9 | Highlights stick out | Offers (red tag), low stock (orange) and the active tab stand out; nothing else uses those colours |
| 10 | Use my design system | Both apps share one set of colour and spacing tokens (`:root`). Keep using them, not new colours |
| 11 | Keep the focus ring | Added: a visible ring on buttons and links for keyboard users (`:focus-visible`); never removed |
| 12 | Nothing scrolls sideways | Checked at 390 px by the end-to-end tests. The category chips scroll on purpose |
| 13 | No thin small text | Raised the last few 12–12.5 px labels (product tags and categories, tab labels, order tracker, pills) to 13 px; nothing smaller now |
| 14 | Urgency in words | "Only 2 left", "held for 15 minutes", "Express closed for today": said, not only coloured |
| 15 | Full screens in svh | Changed to `svh` (with `dvh` as fallback), so the page doesn't jump as the browser bar hides |
| 16 | Tint shadows on colour | The green pass's shadow is tinted green; new coloured surfaces should do the same |
| 17 | Hang the quote marks | No quotes in the apps' large text today. If marketing headings get quotes, hang them |

## Usability tips (from the reels)

| Tip | Status |
|---|---|
| **Main button in the same spot** | Online shop: always the full-width bar at the bottom (Checkout, then Pay). **Scan & Go, for later:** Checkout is in the bottom bar, but Pay sits inside a card under the phone number. Moving it into the same bottom bar would match |
| **Labels above inputs** | Every form field has a visible label above it. Scan & Go's phone and email fields had only placeholder text; they now have labels too. The search and barcode boxes keep a placeholder, as search fields usually do |
| **Errors explain the fix** | Messages say what to do, not just what's wrong ("Enter a valid Safaricom number, e.g. 0712 345 678"). **For later:** two catch-alls remain: "Please check what you entered." (a form the server rejected) and "Something went wrong. Please try again." Point these at the field when the server says which |
| **Preserve scroll position** | Added in the online shop: going to checkout (or the order page) and back returns the product list, and the Orders list, to where you were. Other screens still start at the top |
| **Show progress** | Pay buttons show "Sending…" with a bar; product tiles show while loading; the order page shows Paid → Packing → Ready → Collected; Scan & Go's header names the step |
| **Selected states** | Category chips, delivery and payment choices, tier choices and the tab pill all show which one is chosen |
| **Separate destructive actions** | Delete account used to sit beside Sign out. It's now in its own section below a divider, with its warning, and it has to be held |
| **Empty states teach** | An empty cart now says "Tap + on a product to add it." A search with no results suggests a shorter word and offers **Clear search**. Empty Orders already offers **Start shopping**; an empty Scan & Go basket says how to scan |
| **Explain disabled buttons** | A greyed-out Pay now says why ("Change the items marked in your order first."). So does a greyed-out Send on a problem report. With an empty cart, the cart bar (and its Checkout) slides out of sight rather than sitting there greyed out. Return items says what's needed on the button itself ("Choose what to return") |
| **Readable line length** | Paragraphs stop at about 70 characters on wide screens. On phones the screen is already narrower than that |

## Adding a new tip

1. Add it to the right table above, with where it would fit or why it doesn't.
2. Build it only when a screen needs what it does, and follow the rules at the top.
3. Any new text needs its Kiswahili. Note that it's machine-written until a Kiswahili speaker checks it ([languages](languages.md)).
