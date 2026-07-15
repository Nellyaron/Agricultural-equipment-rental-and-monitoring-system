import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/rental_model.dart';

class RentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback? onTap;

  const RentalCard({
    super.key,
    required this.rental,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rental.equipmentName,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(rental.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      rental.status.toString().split('.').last.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Company: ${rental.companyName}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Period: ${DateFormat('MMM dd').format(rental.startDate)} - ${DateFormat('MMM dd, yyyy').format(rental.endDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Area: ${rental.areaInAcres.toStringAsFixed(2)} acres',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total: \$${rental.totalCost.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  if (rental.paymentStatus != null)
                    Text(
                      'Payment: ${rental.paymentStatus}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
              if (rental.companyPhone != null || rental.companyEmail != null) ...[
                const SizedBox(height: 8),
                Text('Company Phone: ${rental.companyPhone ?? "Not provided"}'),
                const SizedBox(height: 2),
                Text('Company Email: ${rental.companyEmail ?? "Not provided"}'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(RentalStatus status) {
    switch (status) {
      case RentalStatus.pending:
        return Colors.orange;
      case RentalStatus.approved:
        return Colors.blue;
      case RentalStatus.disapproved:
        return Colors.red;
      case RentalStatus.active:
        return Colors.green;
      case RentalStatus.completed:
        return Colors.grey;
      case RentalStatus.cancelled:
        return Colors.red;
    }
  }
}