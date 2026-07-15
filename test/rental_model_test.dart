import 'package:flutter_test/flutter_test.dart';
import 'package:tracktor_app/models/rental_model.dart';

void main() {
  group('Rental.fromJson', () {
    test('parses disapproved status correctly', () {
      final rental = Rental.fromJson({
        'id': 1,
        'farmer_id': 'farmer-1',
        'equipment_id': 2,
        'equipment_name': 'Tractor',
        'company_name': 'Green Farm',
        'start_date': '2026-07-01T00:00:00.000Z',
        'end_date': '2026-07-03T00:00:00.000Z',
        'area_in_acres': 5.0,
        'total_cost': 250.0,
        'status': 'disapproved',
      });

      expect(rental.status, RentalStatus.disapproved);
    });
  });
}
