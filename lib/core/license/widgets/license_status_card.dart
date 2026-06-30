import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// MODEL
//////////////////////////////////////////////////

import '../../license/models/license_status.dart';

class LicenseStatusCard
    extends StatelessWidget {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final LicenseStatus status;

  final int remainingDays;

  final int productLimit;

  final bool isPremium;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const LicenseStatusCard({
    super.key,

    required this.status,

    required this.remainingDays,

    required this.productLimit,

    required this.isPremium,
  });

  //////////////////////////////////////////////////
  // TITLE
  //////////////////////////////////////////////////

  String get title {
    switch (status) {
      case LicenseStatus.trial:
        return 'Trial License';

      case LicenseStatus.freemium:
        return 'Freemium License';

      case LicenseStatus.premium:
        return 'Premium License';

      case LicenseStatus.expired:
        return 'Expired License';
    }
  }

  //////////////////////////////////////////////////
  // DESCRIPTION
  //////////////////////////////////////////////////

  String get description {
    switch (status) {
      case LicenseStatus.trial:
        return '$remainingDays days remaining';

      case LicenseStatus.freemium:
        return '$productLimit product limit';

      case LicenseStatus.premium:
        return 'Unlimited access enabled';

      case LicenseStatus.expired:
        return 'Activation required';
    }
  }

  //////////////////////////////////////////////////
  // COLOR
  //////////////////////////////////////////////////

  Color get color {
    switch (status) {
      case LicenseStatus.trial:
        return Colors.orange;

      case LicenseStatus.freemium:
        return Colors.deepPurple;

      case LicenseStatus.premium:
        return Colors.green;

      case LicenseStatus.expired:
        return Colors.red;
    }
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(
        20,
      ),

      decoration: BoxDecoration(
        color:
            color.withValues(alpha:
          0.08,
        ),

        borderRadius:
            BorderRadius.circular(
          24,
        ),

        border: Border.all(
          color:
              color.withValues(alpha:
            0.18,
          ),
        ),
      ),

      child: Row(
        children: [
          //////////////////////////////////////////////////
          // ICON
          //////////////////////////////////////////////////

          Container(
            width: 58,

            height: 58,

            decoration:
                BoxDecoration(
              color:
                  color.withValues(alpha:
                0.12,
              ),

              shape:
                  BoxShape.circle,
            ),

            child: Icon(
              Icons.verified,

              color: color,

              size: 30,
            ),
          ),

          const SizedBox(
            width: 18,
          ),

          //////////////////////////////////////////////////
          // TEXTS
          //////////////////////////////////////////////////

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                //////////////////////////////////////////////////
                // TITLE
                //////////////////////////////////////////////////

                Text(
                  title,

                  style:
                      const TextStyle(
                    fontSize: 18,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                //////////////////////////////////////////////////
                // DESCRIPTION
                //////////////////////////////////////////////////

                Text(
                  description,

                  style: TextStyle(
                    color:
                        Colors.grey
                            .shade700,
                  ),
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////
          // PREMIUM BADGE
          //////////////////////////////////////////////////

          if (isPremium)
            Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 12,

                vertical: 7,
              ),

              decoration:
                  BoxDecoration(
                color: Colors.green,

                borderRadius:
                    BorderRadius.circular(
                  30,
                ),
              ),

              child: const Text(
                'PREMIUM',

                style: TextStyle(
                  color:
                      Colors.white,

                  fontSize: 11,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}