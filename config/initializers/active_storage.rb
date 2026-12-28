# Photos are sent with the event form. Rails also ships an upload address that
# works without logging in, so anyone could fill the disk. Keep it closed.
Rails.application.config.to_prepare do
  ActiveStorage::DirectUploadsController.before_action { head :not_found }
end
