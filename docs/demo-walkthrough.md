# Demo walkthrough

A 20–25 minute demo of Phase 1, and Phase 2 so far (the online shop and rider delivery), for a partner or pilot store. It runs on one laptop. There's no shelf hardware, no Safaricom account and no real money:
- **M-Pesa** is a simulator that behaves like Daraja.
- **Shelf sensors** are simulated. The real weight-and-camera logic runs on scripted shelf activity.

Everything else is the real software.

## Before the meeting

1. Install [Docker Desktop](https://docs.docker.com/get-docker/) and clone the repo.
2. Run `./scripts/demo.sh` (on Windows, from Git Bash or WSL). The first run builds everything (a few minutes) and prints:
   - the dashboard address, and two logins: `manager` (can change prices and correct counts) and `staff` (can restock and do exit checks)
   - the rider app address and a `rider` login
   - the Scan & Go and online shop addresses, including ones for a phone on the same Wi-Fi
3. Open two windows side by side:
   - **Staff:** http://localhost/dashboard/ (log in as `manager`)
   - **Customer:** http://localhost/shop/. Use a phone if you have one: open the "same Wi-Fi" address the script printed. Otherwise use a narrow browser window.
4. Starting from an earlier demo? `./scripts/demo.sh --reset` gives clean data.
5. **Which tier to show** ([`tiers.md`](tiers.md)): the demo starts with the **smart shelves** (simulated sensors). For a store that wants the low-cost start, run `./scripts/demo.sh --tier standard` first. The shelf panels go and everything else is the same. Section 9 shows switching live in the meeting.

> The customer's camera only works over HTTPS, so on a laptop demo you **type the barcode** instead of scanning. On the hosted version (with a domain), the camera scans for real.

| Barcode to type | Product | Price |
|---|---|---|
| `6161000000040` | Milk 500 ml | KES 65 |
| `6161000000026` | Sugar 1 kg | KES 180 |
| `6161000000064` | Bread 400 g | KES 70 |
| `6161000000033` | Rice 1 kg | KES 220 |

| Phone number to pay with | What the M-Pesa simulator does |
|---|---|
| `0712 345 678` (anything not below) | Pays after 3 seconds |
| ends in `000`, e.g. `0712 345 000` | Customer cancels on the phone |
| ends in `111` | Fails: insufficient funds |

The demo lets one number ask for 20 payments every 10 minutes (`STK_LIMIT_PER_PHONE`), so the whole walkthrough can pay from `0712 345 678`. A live store keeps the default of 3, so nobody's phone can be flooded with PIN prompts.

| Card number to pay with | What the card simulator does |
|---|---|
| `4084 0840 8408 4081` | Pays |
| `4000 0000 0000 0002` | Declined |

## The demo

### 1. The store at a glance (Staff: Overview), 2 min

- **Today:** sales and items sold, starting at zero.
- **Shelves:** each shelf zone and the committed stock of what belongs there.
- **Shelf activity:** live from the shelf sensors. Load cells weigh each zone, and a camera confirms which product moved.
- **Key point: shelf events never change stock on their own.** Someone picking up an item and putting it back costs nothing. Stock changes only when an item is paid for, restocked, or counted.
- **Needs attention:** something the sensors couldn't settle, e.g. an item left on the wrong shelf, or a weight that matches more than one product. Staff check it instead of the system guessing.

### 2. Products and prices (Staff: Products), 2 min

> Signed in as `manager`. Everything below is recorded under the signed-in name.

- **Restock:** type `6161000000040` (milk), quantity `12`, then **Add to stock**. In a store, a handheld scanner types the barcode.
- **Product photos:** tap the grey square next to a product (on a phone the camera opens), take or pick a photo, and it appears in the online shop within seconds. Floor staff can add photos too; only managers remove them.
- **Change a price:** click **Milk 500 ml** in the list, change the price to `70`, then **Save product**. Scan & Go charges the new price within 30 seconds.
- **An offer:** under **Discounts**, pick Sugar 1 kg, enter `10` and **% off**, then **Start offer**. The online shop shows KES 162 with KES 180 crossed out and a **10% off** tag, and charges KES 162. **End** stops it.
- **Who's allowed:** in a private window, sign in as `staff`. The price editor is gone, and staff can restock but not change prices. Each person has their own login.
- **Stock count:** under **Stock count**, type `6161000000026` (sugar), counted `9`, then **Save count**. It shows what the records said and corrects stock to the count, under your name. **Recent counts** keeps the history. This is how a store without shelf sensors keeps its stock right.
- **The store's own system:** every stock change is queued to sync with the store's existing till system (see **Retailer sync** at the top of the Overview). We connect to the store's POS rather than replace it.

### 3. The customer shops (Customer: Scan & Go), 3 min

- **Scan:** type `6161000000040` twice and `6161000000026` once. Show the running total and the + / − buttons.
- **Pay:** tap **Checkout**, enter `0712 345 678`, then **Pay**.
  - Narrate: "an M-Pesa prompt now appears on the customer's phone and they enter their PIN."
  - The simulator approves it after 3 seconds.
- **The PAID pass:** order code, QR code, M-Pesa reference, and a live clock. The clock makes an old screenshot easy to spot at the door.

**Optional, pay by card** (for visitors without M-Pesa, such as travellers at a duty-free shop):
- Start a new basket and tap **Checkout**. Choose **Card** and type an email address.
- The phone goes to a test card payment page. Type `4084 0840 8408 4081`, then pay.
- The phone comes back to the same green **PAID** pass, with "Paid by card Visa •••• 4081".
- Point out that card details are typed on the card provider's page, never on ours.
- `4000 0000 0000 0002` shows a declined card: nothing is charged, and the customer can try again or pay with M-Pesa.

**Optional, a failed payment:** start a new basket, add bread, and pay with `0712 345 000`.
- The customer "cancels" and the app says nothing was charged.
- Pay again with `0712 345 678` and it goes through. It's the same order, so no duplicate is created.

### 4. Leaving the store (Staff: Exit check), 2 min

- **Check the pass:** type the 8-character code from the customer's pass (in a store, a handheld scanner reads the QR).
- **PAID ✓** shows exactly what was bought, so staff can compare it with the bag.
- **Confirm:** press **Confirm**. It's recorded under whoever is signed in. The customer's pass turns grey and says **CHECKED OUT**.
- **Try to reuse it:** check the same code again and it shows **PASS ALREADY USED**, with the time and the staff name.

### 5. The online shop (Customer: http://localhost/store/), 3 min

Open the online shop in the customer window (or on the phone, using the "same Wi-Fi" address).

- **Live availability:** the line under the search box reads "Live from the store shelves". Each product shows **In stock**, **Only N left** or **Out of stock**. What's promised online is the committed stock, less anything someone is paying for right now, less what shoppers in the store picked up in the last few minutes (the shelf sensors), less one kept back.
- **Substitutes:** **Brown sugar 1 kg** is sold out, so the shop suggests **Sugar 1 kg** from the same category. Tap **Add** on the suggestion.
- **Nearly gone:** **Brown bread 400 g** shows "Only 2 left". Add it and press **+**: the button stops at 2, and the shop suggests **Bread 400 g** instead.
- **Cart:** tap the cart bar at the bottom to see the cart over the shop, change quantities, then **Keep shopping**. Nothing is lost.
- **Order:** tap **Checkout**, enter a name and `0712 345 678`, then **Pay with M-Pesa**. The page moves to **Paid · we're packing it**, with a collection pass.
- **Buy again:** under **Orders** at the bottom, each past order has **Buy again**, which puts the same items back in the cart (skipping anything sold out).
- **The other channels see it at once:** back in the shop, Brown bread now shows **Out of stock**, because the online order took the last two. A Scan & Go shopper or another online customer can't be sold the same loaves.

Now switch to the staff window:

- **Online orders:** the order is under **To pack**, with the customer's name and where each item is: **Shelf A2** for the sugar, **Store room** for the brown bread, which isn't on a sensor shelf. Press **Packed: ready for collection**. Within a few seconds the customer's page says **Ready to collect**.
- **Collection:** on **Exit check**, type the code from the customer's pass. It shows **ONLINE ORDER · PAID ✓**, who's collecting and who packed it. Press **Confirm** and the customer's pass turns grey: **Collected**.
- **Texts:** back on **Online orders**, scroll to **Texts to customers**. The customer was texted when they paid and when the order was ready, with the exact words. In the demo the texts aren't sent; in a live store they go out by SMS through Africa's Talking. **Send again** is there for "I never got the text".

### 6. Delivery by rider (Customer, Rider and Staff), 4 min

Open a third window for the rider: http://localhost/rider/, signed in as `rider`. A second phone works best.

- **Rider:** save a phone number, then tap **Start shift**.
- **Customer:** in the online shop, tap **Delivery or collect?** at the top, before shopping.
  - Tap **Pick on the map** and tap somewhere a few km from the centre. The sheet shows the distance, the **Express** fee (about an hour) and the **Choose a time** fee with the next slot. The fee goes up with distance.
  - Now tap somewhere far out, like Thika. It says it's too far (over 20 km) and to collect in store instead. Point out that the customer learns this before shopping, not at checkout. Move the pin back.
  - Add something, tap **Checkout** and choose **Deliver to me**. Pick **Express**, or **Choose a time** and a slot. Outside the store's Express hours (in the evening, say) only **Choose a time** is open. The total updates.
  - Type an address and pay with `0712 345 678`.
  - The order page shows a big **4-digit delivery code**. Point it out: the rider can't finish without it.
- **Rider:** the job appears under **Waiting for a rider**, with only the distance, **Express** or the time slot, and the fee. Express jobs come first. Tap **Accept**.
  - The customer's name, address, **Call** and **Map** now appear.
  - On the customer's page, "Your rider" appears with a **Call** button.
- **Staff (Online orders):** the card shows the distance, **Express** or the slot, and the rider.
  - Press **Packed: ready for the rider**, then **Hand to rider**. That records the parcel leaving the store.
  - The order moves to **Out for delivery**, and the customer's page says **On the way**.
- **Texts:** under **Texts to customers**, the delivery's "paid" text carries the delivery code (shown to staff as `****`: only the customer sees it), and the "on the way" text names the rider and their number.
- **Rider:** type a wrong code first. It's refused: "4 tries left". Then type the customer's code and tap **Delivered**. The customer's page shows **Delivered**.
- **If something goes wrong:** on another delivery, the rider taps **Problem** and types "Customer not answering". The dashboard card turns red and shows the customer's number to call. **Rider tries again** sends the rider back out.

### 6b. Accounts and loyalty points (Customer and Manager), 3 min

- **Customer:** in the online shop, open the **Account** tab. It shows the offer: 1 point for every KES 100 spent, and 100 points take KES 50 off. In the demo, new members also get 150 points when they join (`LOYALTY_WELCOME_POINTS`; a live store sets its own, or none), so spending points can be shown straight away.
  - Tap **Create account** and fill in a name, phone number, email and date of birth. Gender is optional.
  - Open **Privacy notice** and point out what's kept and why, and that the customer can delete it all. Tick the box and tap **Email me a code**.
- **Manager (dashboard, Loyalty):** email isn't connected for the demo, so the shop keeps its emails here. Read the 6-digit code from the newest one.
- **Customer:**
  - Type the code. They're signed in and see their points card.
  - Add a photo by tapping the round picture, if you like.
  - Shop and check out: name and number are filled in, and the order shows "You'll earn N points".
  - Pay. After payment the receipt says how many points were earned and the Account tab shows the new balance.
  - With the welcome points, checkout already offers **Use 100 points: KES 50 off**. Tick it: the total drops, and that's what M-Pesa charges.
- **Scan & Go earns too:** open Scan & Go, tap **Sign in** on the points card and enter the same email. Read the new code on the Loyalty page. Scan and pay: the receipt shows the points earned, and with 100 points checkout offers **Use 100 points: KES 50 off** here too.
- **Orders tab:** signed in, it says "On all your devices". Sign in on another phone and the same orders, with **Buy again**, are there.
- **Manager:** the Loyalty page shows members (name and a masked email, never birthdays or gender), points earned and spent, and discounts given.
- **Switch it off:** set `LOYALTY_ENABLED=false` and restart. Accounts and orders keep working, points disappear from the shop, and balances are kept for later.

### 6c. Returns (Customer, Staff and Manager), 3 min

- **Customer:** open a paid online order. The **Returns** card says returns are accepted for 14 days.
  - Tap **Return items**. Milk and bread are greyed out: food that goes off can't be returned.
  - Choose 1 sugar, pick a reason, tick **unopened and in the same state**, and send. The card says to bring the items to the store.
- **Staff (dashboard, Returns):** the request is under **Waiting to be checked**. Staff can also take a return at the counter: type the receipt code from a Scan & Go pass, choose the items and record it.
- **Manager:**
  - Tick **I've checked: unopened…** and **Approve**. The items go back into stock; check the stock figure on Overview.
  - Under **Approved: refund due**, choose M-Pesa, type the refund reference and press **Refund given**. Within a few seconds the customer's order page shows **Refunded**.
  - Refuse another return with a reason ("Opened"). The customer sees the reason.
- **Point out:** refunds are paid by hand for now, so nothing moves money without a person; every step records who did it.

### 6d. Problem reports (Customer and Staff), 2 min

- **Customer:** on an order page, tap **Problem with this order?** The order number is filled in. Choose **An order**, write "The sugar was missing", optionally add a photo, and send. The page gives a reference.
- **Customer, again:** report **The app isn't working**. Point out the note that the page and browser details go along, so the customer doesn't have to explain their phone.
- **Staff (dashboard, Reports):** both reports are under **To do**. The app one shows **Page and browser details**.
  - Type a reply and press **I'm on it**, then **Resolved**.
  - Resolving needs a reply to the customer.
- **Customer:** the Account tab shows the report as **Resolved** with the store's reply.
- **Scan & Go** has the same **Report a problem** at the bottom of its page.

### 6e. Airport mode (optional; Customer and Staff), 3 min

- **The point:** the same Scan & Go works for a duty-free shop. Travellers don't sign up: their boarding pass says who they are and where they're flying.
- **Switch:** run `./scripts/demo.sh --mode airport` (Jomo Kenyatta International, NBO, with a demo departures board). Reload Scan & Go.
- **Customer:** Scan & Go opens on **Scan your boarding pass**.
  - Scan a boarding pass barcode, or tap **Type my flight details instead** and enter a name, **KQ 100** and **LHR**.
  - The flight, gate and departure time show at the top. Try **KQ 200**: it isn't leaving NBO today, so it's refused.
  - Shop and pay as usual. The receipt shows the flight.
- **Staff (Exit check):** scan the exit pass. **PAID** shows the traveller's name, flight and seat, to compare with their boarding pass.
- **Point out:** the booking reference on the pass is never stored. `./scripts/demo.sh --mode shop` switches back.

### 6f. Kiswahili (Customer), 2 min

- **The point:** customers shop in the language they're comfortable in. Everything a customer sees can be in Kiswahili, including the texts about their order.
- **Show it:** in the online shop, tap **SW** at the top right. The shop switches to Kiswahili, and so do the server's messages: try paying with **0812 345 678**.
  - Place an order. The order page is in Kiswahili, and so is the text the customer gets (dashboard, **Online orders**, the texts at the bottom).
  - Open Scan & Go on the same phone: it's in Kiswahili too.
- **Point out:** a signed-in customer's language is kept on their account and follows them to another phone. Product names stay as the store enters them.
- **Be upfront:** the Kiswahili was written by an AI assistant (Claude) and hasn't been checked by a Kiswahili speaker yet. If anyone in the room speaks Kiswahili, their corrections are welcome.

### 7. Back to the store view (Staff: Overview), 2 min

- **Today:** now shows the paid sales and items sold.
- **Stock:** dropped by exactly what was paid for, and nothing else.
- **Recent sales:** shows the M-Pesa references.
- **The shelf view keeps moving.** A misplaced item turns up under **Needs attention**: the shelf system noticed something left on the wrong shelf.

### 8. Questions people usually ask

- **"What if the internet drops?"** The shelf system runs in the store. Changes queue up and sync when the connection is back.
- **"What if our counts and yours differ?"** The **Differences** panel shows each one. Staff count the shelf and the system corrects itself, with the reason recorded.
- **"Do we have to replace our till?"** No. We connect to the store's existing POS.
- **"Can the online shop sell something that isn't there?"** It promises less than the ledger says (see section 5), and the last check happens in the same step that records the order, so two customers can't both buy the last one. Delivered orders work the same way, and a rider can't mark an order delivered without the customer's code.
- **"Do we need Glovo or Uber?"** Not to start: the store's own riders use the rider app. A courier company can be plugged in later for busy times.
- **"Do we have to buy shelf hardware?"** No. The Standard tier runs without it; see section 9. Shelves can be added later, one aisle at a time.
- **"What's real here?"** All the software is. The two simulated pieces are M-Pesa (until the store's Paybill or Till is connected) and the shelf sensors (until the bench prototype is wired in).

### 9. The two tiers (optional), 2 min

- **The point:** the same system comes in two tiers. **Standard** needs no shelf hardware: barcodes, sales and stock counts keep stock right. **Smart Shelves** adds the sensors for a live view of the shelf. A store starts on Standard and adds the hardware later without losing anything.
- **Show it:** run `./scripts/demo.sh --tier standard` and reload the dashboard. The Shelves, Needs attention and Shelf activity panels are gone. Sales, stock, counts, online orders, delivery and texts work just the same. `./scripts/demo.sh --tier smart` brings the shelves back.

## After the demo

- `./scripts/demo.sh --stop` stops everything and keeps the data.
- `./scripts/demo.sh --reset` wipes the demo data and starts fresh.
