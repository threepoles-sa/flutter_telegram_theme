enum InvitationRequestResponse {
  accept,
  reject,
  cancel;

   bool get isAccept => this == InvitationRequestResponse.accept;
   bool get isReject => this == InvitationRequestResponse.reject;
   bool get isCancel => this == InvitationRequestResponse.cancel;
}