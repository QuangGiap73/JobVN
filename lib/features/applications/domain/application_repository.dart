import 'application_form.dart';

abstract interface class ApplicationRepository {
  Future<ApplicationFormData> getForm(String jobId);
  Future<String> submit(SubmitApplicationInput input);
}
