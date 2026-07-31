#!/usr/bin/env python3
"""Bulk-upgrade Material icons to rounded/filled premium variants.

Preserves the bottom-navigation icons in dashboard_screen.dart.
"""
import re
from pathlib import Path
from typing import Optional, Set

PROJECT_ROOT = Path(__file__).resolve().parent.parent
LIB_DIR = PROJECT_ROOT / "lib"
DASHBOARD = LIB_DIR / "presentation/screens/dashboard/dashboard_screen.dart"

# Lines (1-based) that contain the bottom NavigationDestination icons.
BOTTOM_NAV_LINES: Set[int] = {
    127, 128, 129, 130,
    132, 133, 134, 135,
    137, 138, 139, 140,
    142, 143, 144, 145,
}

# Ordered replacements. Longer names are placed first to be safe, although
# word-boundary matching makes order mostly unnecessary.
REPLACEMENTS = [
    # Outlined -> rounded (premium solid)
    ("Icons.account_balance", "Icons.account_balance_rounded"),
    ("Icons.account_balance_wallet_outlined", "Icons.account_balance_wallet_rounded"),
    ("Icons.backspace_outlined", "Icons.backspace_rounded"),
    ("Icons.bar_chart_outlined", "Icons.bar_chart_rounded"),
    ("Icons.category_outlined", "Icons.category_rounded"),
    ("Icons.check_circle_outline", "Icons.check_circle_rounded"),
    ("Icons.description_outlined", "Icons.description_rounded"),
    ("Icons.discount_outlined", "Icons.discount_rounded"),
    ("Icons.email_outlined", "Icons.email_rounded"),
    ("Icons.info_outline", "Icons.info_rounded"),
    ("Icons.inventory_2_outlined", "Icons.inventory_2_rounded"),
    ("Icons.label_outline", "Icons.label_rounded"),
    ("Icons.local_shipping_outlined", "Icons.local_shipping_rounded"),
    ("Icons.location_city_outlined", "Icons.location_city_rounded"),
    ("Icons.location_on_outlined", "Icons.location_on_rounded"),
    ("Icons.lock_outline", "Icons.lock_rounded"),
    ("Icons.map_outlined", "Icons.map_rounded"),
    ("Icons.money_off_outlined", "Icons.money_off_rounded"),
    ("Icons.notifications_outlined", "Icons.notifications_rounded"),
    ("Icons.person_outline", "Icons.person_rounded"),
    ("Icons.phone_outlined", "Icons.phone_rounded"),
    ("Icons.pin_drop_outlined", "Icons.pin_drop_rounded"),
    ("Icons.privacy_tip_outlined", "Icons.privacy_tip_rounded"),
    ("Icons.receipt", "Icons.receipt_rounded"),
    ("Icons.receipt_outlined", "Icons.receipt_rounded"),
    ("Icons.receipt_long_outlined", "Icons.receipt_long_rounded"),
    ("Icons.request_quote_outlined", "Icons.request_quote_rounded"),
    ("Icons.settings_outlined", "Icons.settings_rounded"),
    ("Icons.shopping_bag_outlined", "Icons.shopping_bag_rounded"),
    ("Icons.shopping_cart_outlined", "Icons.shopping_cart_rounded"),
    ("Icons.social_distance", "Icons.social_distance_rounded"),

    # Base -> rounded (premium solid)
    ("Icons.account_balance_wallet", "Icons.account_balance_wallet_rounded"),
    ("Icons.add_photo_alternate", "Icons.add_photo_alternate_rounded"),
    ("Icons.add_shopping_cart", "Icons.add_shopping_cart_rounded"),
    ("Icons.add_box", "Icons.add_box_rounded"),
    ("Icons.add", "Icons.add_rounded"),
    ("Icons.arrow_forward_ios", "Icons.arrow_forward_ios_rounded"),
    ("Icons.arrow_downward", "Icons.arrow_downward_rounded"),
    ("Icons.arrow_upward", "Icons.arrow_upward_rounded"),
    ("Icons.assessment", "Icons.assessment_rounded"),
    ("Icons.backup", "Icons.backup_rounded"),
    ("Icons.bar_chart", "Icons.bar_chart_rounded"),
    ("Icons.batch_prediction", "Icons.batch_prediction_rounded"),
    ("Icons.block", "Icons.block_rounded"),
    ("Icons.bluetooth_connected", "Icons.bluetooth_connected_rounded"),
    ("Icons.bluetooth_disabled", "Icons.bluetooth_disabled_rounded"),
    ("Icons.bluetooth_searching", "Icons.bluetooth_searching_rounded"),
    ("Icons.bluetooth", "Icons.bluetooth_rounded"),
    ("Icons.business", "Icons.business_rounded"),
    ("Icons.calendar_month", "Icons.calendar_month_rounded"),
    ("Icons.calendar_today", "Icons.calendar_today_rounded"),
    ("Icons.camera_alt", "Icons.camera_alt_rounded"),
    ("Icons.chat", "Icons.chat_rounded"),
    ("Icons.check_circle", "Icons.check_circle_rounded"),
    ("Icons.check", "Icons.check_rounded"),
    ("Icons.clear", "Icons.clear_rounded"),
    ("Icons.close", "Icons.close_rounded"),
    ("Icons.crop", "Icons.crop_rounded"),
    ("Icons.currency_rupee", "Icons.currency_rupee_rounded"),
    ("Icons.dark_mode", "Icons.dark_mode_rounded"),
    ("Icons.dashboard_customize", "Icons.dashboard_customize_rounded"),
    ("Icons.delete_forever", "Icons.delete_forever_rounded"),
    ("Icons.delete", "Icons.delete_rounded"),
    ("Icons.document_scanner", "Icons.document_scanner_rounded"),
    ("Icons.download", "Icons.download_rounded"),
    ("Icons.edit", "Icons.edit_rounded"),
    ("Icons.email", "Icons.email_rounded"),
    ("Icons.file_download", "Icons.file_download_rounded"),
    ("Icons.filter_list_off", "Icons.filter_list_off_rounded"),
    ("Icons.filter_list", "Icons.filter_list_rounded"),
    ("Icons.folder", "Icons.folder_rounded"),
    ("Icons.format_list_numbered", "Icons.format_list_numbered_rounded"),
    ("Icons.help", "Icons.help_rounded"),
    ("Icons.home_outlined", "Icons.home_rounded"),
    ("Icons.history", "Icons.history_rounded"),
    ("Icons.info", "Icons.info_rounded"),
    ("Icons.language", "Icons.language_rounded"),
    ("Icons.light_mode", "Icons.light_mode_rounded"),
    ("Icons.local_shipping", "Icons.local_shipping_rounded"),
    ("Icons.location_city", "Icons.location_city_rounded"),
    ("Icons.location_on", "Icons.location_on_rounded"),
    ("Icons.lock", "Icons.lock_rounded"),
    ("Icons.map", "Icons.map_rounded"),
    ("Icons.money_off", "Icons.money_off_rounded"),
    ("Icons.notifications_active", "Icons.notifications_active_rounded"),
    ("Icons.notifications", "Icons.notifications_rounded"),
    ("Icons.open_in_full", "Icons.open_in_full_rounded"),
    ("Icons.payment", "Icons.payment_rounded"),
    ("Icons.payments", "Icons.payments_rounded"),
    ("Icons.pending", "Icons.pending_rounded"),
    ("Icons.percent", "Icons.percent_rounded"),
    ("Icons.people", "Icons.people_rounded"),
    ("Icons.people_alt", "Icons.people_alt_rounded"),
    ("Icons.people_outline", "Icons.people_rounded"),
    ("Icons.person_add", "Icons.person_add_rounded"),
    ("Icons.person", "Icons.person_rounded"),
    ("Icons.phone", "Icons.phone_rounded"),
    ("Icons.photo_library", "Icons.photo_library_rounded"),
    ("Icons.picture_as_pdf", "Icons.picture_as_pdf_rounded"),
    ("Icons.price_change", "Icons.price_change_rounded"),
    ("Icons.pin_drop", "Icons.pin_drop_rounded"),
    ("Icons.print", "Icons.print_rounded"),
    ("Icons.privacy_tip", "Icons.privacy_tip_rounded"),
    ("Icons.qr_code", "Icons.qr_code_rounded"),
    ("Icons.qr_code_scanner", "Icons.qr_code_scanner_rounded"),
    ("Icons.receipt_long", "Icons.receipt_long_rounded"),
    ("Icons.refresh", "Icons.refresh_rounded"),
    ("Icons.request_quote", "Icons.request_quote_rounded"),
    ("Icons.restore", "Icons.restore_rounded"),
    ("Icons.schedule", "Icons.schedule_rounded"),
    ("Icons.search", "Icons.search_rounded"),
    ("Icons.share", "Icons.share_rounded"),
    ("Icons.shield", "Icons.shield_rounded"),
    ("Icons.shopping_bag", "Icons.shopping_bag_rounded"),
    ("Icons.shopping_cart", "Icons.shopping_cart_rounded"),
    ("Icons.show_chart", "Icons.show_chart_rounded"),
    ("Icons.speed", "Icons.speed_rounded"),
    ("Icons.star_border", "Icons.star_border_rounded"),
    ("Icons.star_half", "Icons.star_half_rounded"),
    ("Icons.star", "Icons.star_rounded"),
    ("Icons.straighten", "Icons.straighten_rounded"),
    ("Icons.summarize", "Icons.summarize_rounded"),
    ("Icons.timelapse", "Icons.timelapse_rounded"),
    ("Icons.title", "Icons.title_rounded"),
    ("Icons.today", "Icons.today_rounded"),
    ("Icons.trending_down", "Icons.trending_down_rounded"),
    ("Icons.trending_flat", "Icons.trending_flat_rounded"),
    ("Icons.trending_up", "Icons.trending_up_rounded"),
    ("Icons.tune", "Icons.tune_rounded"),
    ("Icons.upload", "Icons.upload_rounded"),
    ("Icons.verified_user", "Icons.verified_user_rounded"),
    ("Icons.warning", "Icons.warning_rounded"),
    ("Icons.workspace_premium", "Icons.workspace_premium_rounded"),
]

# Build regex patterns with word boundaries so we don't match partial identifiers.
PATTERNS = [(re.compile(rf"\b{re.escape(old)}\b"), new) for old, new in REPLACEMENTS]


def upgrade_file(path: Path, preserve_lines: Optional[Set[int]] = None) -> int:
    preserve_lines = preserve_lines or set()
    original_lines = path.read_text().splitlines(keepends=True)
    modified_lines = []
    changes = 0

    for idx, line in enumerate(original_lines, start=1):
        if idx in preserve_lines:
            modified_lines.append(line)
            continue

        new_line = line
        for pattern, replacement in PATTERNS:
            new_line, count = pattern.subn(replacement, new_line)
            changes += count
        modified_lines.append(new_line)

    if changes:
        path.write_text("".join(modified_lines))

    return changes


def main() -> None:
    total_changes = 0
    for dart_file in LIB_DIR.rglob("*.dart"):
        preserve = BOTTOM_NAV_LINES if dart_file == DASHBOARD else None
        total_changes += upgrade_file(dart_file, preserve)

    print(f"Updated {total_changes} icon reference(s).")


if __name__ == "__main__":
    main()
