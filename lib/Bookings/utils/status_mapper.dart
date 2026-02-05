/// Utility to normalize booking status strings across the app.
/// 
/// All status comparisons should use the normalized lowercase format:
/// - "pending" = waiting for approval
/// - "current" = approved and in progress
/// - "complete" = completed by service provider
/// - "cancel" = cancelled by service provider
class StatusMapper {
  /// Normalizes any booking status string to lowercase standard format
  static String normalizeStatus(String? status) {
    if (status == null || status.isEmpty) {
      return '';
    }
    
    final normalized = status.toLowerCase().trim();
    
    // Handle common variations
    if (normalized == 'completed') {
      return 'complete';
    }
    if (normalized == 'cancelled') {
      return 'cancel';
    }
    if (normalized == 'approved' || normalized == 'booking approved') {
      return 'current';
    }
    if (normalized == 'waiting for approval') {
      return 'pending';
    }
    
    // Return standard normalized formats
    if (['pending', 'current', 'complete', 'cancel'].contains(normalized)) {
      return normalized;
    }
    
    // Default fallback
    return normalized;
  }
}
