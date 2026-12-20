import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/notice_banner.dart';
import 'package:pms/ui/core/ui/notification_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';

/// The components added for notifications: inbox items, read and unread, and
/// the banner shown while notifications are off.
class NotificationSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: NotificationSampleContent(),
  );
}

/// Shared with the screenshot test, so both show the same states.
class NotificationSampleContent extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NoticeBanner(
        icon: Icons.notifications_off_outlined,
        title: 'Notifications are off',
        message: 'You will miss rent reminders and payment confirmations.',
        actionLabel: 'Turn on',
        onAction: () {},
      ),
      const SizedBox(height: Spacing.md),
      SectionCard(
        title: 'Inbox',
        padded: false,
        child: Column(
          children: [
            NotificationTile(
              icon: Icons.payments_outlined,
              title: 'Payment recorded',
              body: 'RWF 150,000 paid on 06/01/2027 for Kigali Heights · A1.',
              time: '09:15',
              unread: true,
              unreadLabel: 'Unread',
              onTap: () {},
            ),
            NotificationTile(
              icon: Icons.schedule,
              title: 'Rent is late',
              body:
                  'RWF 50,000 for Kigali Heights · A1 is unpaid since '
                  '05/01/2027.',
              time: '08:00',
              unread: true,
              unreadLabel: 'Unread',
              onTap: () {},
            ),
            NotificationTile(
              icon: Icons.campaign_outlined,
              title: 'Water cut on Saturday',
              body:
                  'No water on Saturday from 8 to 12 while the tank is '
                  'cleaned.',
              time: '04/01/2027',
              unread: false,
              unreadLabel: 'Unread',
              onTap: () {},
            ),
          ],
        ),
      ),
    ],
  );
}
