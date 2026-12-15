#!/usr/bin/env python3
"""Interactive CLI script to log into T9A (tknowage) and fetch all order types."""

from __future__ import annotations

import argparse
import getpass
import json
import sys
import urllib.error
import urllib.request
from typing import Any

BASE_URL = "https://api.tknowage.in"

USER_ORDER_ENDPOINTS = (
    ("Book Orders (Buy / Rent / Cart)", "/api/Order/Order/user"),
    ("Rent Requests (My Orders)", "/api/RentRequest/my-orders"),
    ("Membership Purchases", "/api/MembershipPurchase/my"),
    ("Lister Rent Requests (Incoming)", "/api/RentRequest/lister"),
)


def _normalize_mobile(raw: str) -> str:
    value = raw.strip()
    digits = "".join(ch for ch in value if ch.isdigit())
    if len(digits) == 12 and digits.startswith("91"):
        return digits[2:]
    if len(digits) == 11 and digits.startswith("0"):
        return digits[1:]
    if len(digits) == 10:
        return digits
    return value


def _http_json(
    method: str,
    path: str,
    *,
    body: dict[str, Any] | None = None,
    token: str | None = None,
) -> tuple[int, Any]:
    url = f"{BASE_URL}{path}"
    data = json.dumps(body).encode("utf-8") if body is not None else None
    headers = {
        "Accept": "application/json",
        "Content-Type": "application/json",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            raw_text = resp.read().decode("utf-8", errors="replace")
            return resp.status, _try_parse_json(raw_text)
    except urllib.error.HTTPError as exc:
        raw_text = exc.read().decode("utf-8", errors="replace")
        return exc.code, _try_parse_json(raw_text)


def _try_parse_json(raw_text: str) -> Any:
    text = raw_text.strip()
    if not text:
        return {}
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        return {"raw": text}


def _unwrap_data(payload: Any) -> Any:
    if isinstance(payload, dict) and "data" in payload:
        return payload["data"]
    return payload


def _extract_token(payload: Any) -> str | None:
    if not isinstance(payload, dict):
        return None
    for candidate in (
        payload.get("token"),
        payload.get("data", {}).get("token")
        if isinstance(payload.get("data"), dict)
        else None,
        payload.get("data", {}).get("profile", {}).get("token")
        if isinstance(payload.get("data"), dict)
        and isinstance(payload["data"].get("profile"), dict)
        else None,
    ):
        if isinstance(candidate, str) and candidate.strip():
            return candidate.strip()
    return None


def _extract_error_message(payload: Any, status: int) -> str:
    if isinstance(payload, dict):
        for key in ("message", "error", "title"):
            val = payload.get(key)
            if isinstance(val, str) and val.strip():
                return val.strip()
        errors = payload.get("errors")
        if isinstance(errors, dict) and errors:
            first_val = next(iter(errors.values()))
            if isinstance(first_val, list) and first_val:
                return str(first_val[0])
            return str(first_val)
    return f"HTTP {status}"


def _extract_items(payload: Any) -> list[dict[str, Any]]:
    unwrapped = _unwrap_data(payload)
    if isinstance(unwrapped, list):
        return [item for item in unwrapped if isinstance(item, dict)]
    if isinstance(unwrapped, dict):
        for key in ("orders", "items", "purchases", "requests", "data", "results"):
            nested = unwrapped.get(key)
            if isinstance(nested, list):
                return [item for item in nested if isinstance(item, dict)]
        if unwrapped:
            return [unwrapped]
    return []


def _first_present(item: dict[str, Any], keys: tuple[str, ...]) -> Any:
    for key in keys:
        if key in item and item[key] not in (None, ""):
            return item[key]
    return None


def _summarize_order(item: dict[str, Any]) -> str:
    order_no = _first_present(
        item, ("orderNo", "purchaseNo", "requestNo", "id", "orderId")
    )
    status = _first_present(
        item, ("orderStatus", "status", "paymentStatus", "itemStatus")
    )
    amount = _first_present(
        item,
        (
            "grandTotal",
            "payableAmount",
            "totalAmount",
            "subTotal",
            "amount",
            "price",
            "subtotal",
            "rentAmount",
        ),
    )
    created = _first_present(
        item,
        ("createdDate", "createdAt", "orderDate", "purchasedAt", "startDate", "date"),
    )
    title = _first_present(
        item, ("planName", "membershipName", "title", "bookTitle")
    )

    nested_items = item.get("items") or item.get("orderItems") or []
    if not title and isinstance(nested_items, list) and nested_items:
        titles = []
        for entry in nested_items:
            if not isinstance(entry, dict):
                continue
            label = str(entry.get("title") or entry.get("bookTitle") or "").strip()
            if not label and entry.get("listingId"):
                label = f"Listing #{entry['listingId']} (qty {entry.get('quantity', 1)})"
            if label:
                titles.append(label)
        if titles:
            title = ", ".join(titles)

    if not status and isinstance(item.get("events"), list) and item["events"]:
        last_ev = item["events"][-1]
        if isinstance(last_ev, dict):
            status = last_ev.get("eventText") or last_ev.get("eventCode")
            if not created:
                created = last_ev.get("createdDate")

    parts = [f"#{order_no or '?'}"]
    if status:
        parts.append(f"[{status}]")
    if amount is not None:
        parts.append(f"Rs.{amount}")
    if title:
        parts.append(f"- {title}")
    if created:
        parts.append(f"({str(created)[:19]})")
    return " ".join(parts)


def login(mobile: str, password: str) -> tuple[str, dict[str, Any]]:
    normalized = _normalize_mobile(mobile)
    status, payload = _http_json(
        "POST",
        "/api/Auth/login",
        body={"emailOrMobile": normalized, "password": password},
    )
    if status >= 400 or (isinstance(payload, dict) and payload.get("success") is False):
        raise RuntimeError(f"Login failed ({status}): {_extract_error_message(payload, status)}")

    token = _extract_token(payload)
    if not token:
        raise RuntimeError("Login succeeded, but no JWT token was found in the response.")
    return token, payload if isinstance(payload, dict) else {}


def fetch_all_orders(token: str) -> dict[str, Any]:
    results: dict[str, Any] = {}
    for label, path in USER_ORDER_ENDPOINTS:
        status, payload = _http_json("GET", path, token=token)
        if status == 200 and not (
            isinstance(payload, dict) and payload.get("success") is False
        ):
            items = _extract_items(payload)
            results[label] = {
                "endpoint": path,
                "status": status,
                "count": len(items),
                "items": items,
            }
        elif status == 404 or status == 403:
            results[label] = {
                "endpoint": path,
                "status": status,
                "count": 0,
                "items": [],
                "note": _extract_error_message(payload, status),
            }
        else:
            results[label] = {
                "endpoint": path,
                "status": status,
                "count": 0,
                "items": [],
                "error": _extract_error_message(payload, status),
            }
    return results


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    parser = argparse.ArgumentParser(
        description="Log in to T9A server and fetch all orders of all types.",
    )
    parser.add_argument("-m", "--mobile", help="Registered mobile number (or email)")
    parser.add_argument("-p", "--password", help="Account password")
    parser.add_argument(
        "--json",
        action="store_true",
        help="Print full raw JSON output after login",
    )
    parser.add_argument(
        "-o",
        "--out",
        help="Optional file path to save the fetched JSON report",
    )
    args = parser.parse_args()

    mobile = args.mobile or input("Enter mobile number: ").strip()
    if not mobile:
        print("Mobile number is required.", file=sys.stderr)
        return 1

    password = args.password or getpass.getpass("Enter password: ")
    if not password:
        print("Password is required.", file=sys.stderr)
        return 1

    try:
        token, _ = login(mobile, password)
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    print("Login successful. Fetching orders from all endpoints...\n")
    all_orders = fetch_all_orders(token)

    if args.out:
        with open(args.out, "w", encoding="utf-8") as fh:
            json.dump(all_orders, fh, indent=2, ensure_ascii=False)
        print(f"Saved JSON report to {args.out}\n")

    if args.json:
        print(json.dumps(all_orders, indent=2, ensure_ascii=False))
        return 0

    total_count = 0
    for label, section in all_orders.items():
        items = section["items"]
        total_count += len(items)
        print(f"=== {label} ({section['endpoint']}) — {len(items)} ===")
        if "error" in section:
            print(f"  [!] Error ({section['status']}): {section['error']}")
        elif not items:
            note = section.get("note")
            print(f"  (No records{f' - {note}' if note else ''})")
        else:
            for idx, item in enumerate(items, start=1):
                print(f"  {idx}. {_summarize_order(item)}")
        print()

    print(f"Total orders across all types: {total_count}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
