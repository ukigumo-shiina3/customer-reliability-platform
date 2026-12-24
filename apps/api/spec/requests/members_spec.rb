require "rails_helper"

RSpec.describe "Members" do
  let(:update_role) do
    <<~GRAPHQL
      mutation($id: ID!, $role: MemberRole!) { updateMemberRole(memberId: $id, role: $role) { id role } }
    GRAPHQL
  end
  let(:admin) { create_member(role: "admin") }
  let(:colleague) { create_member(role: "cs", organization: admin.organization) }
  let(:outsider) { create_member(role: "cs", organization: Organization.create!(name: "別の会社")) }

  it "lists only members of the current organization" do
    colleague
    outsider

    ids = graphql("{ members { id } }", as: admin).dig("data", "members").pluck("id")

    expect(ids).to eq([ admin.id.to_s, colleague.id.to_s ])
  end

  it "lets an admin change a role, effective on the member's next request" do
    token = Session.start!(colleague).token

    graphql(update_role, as: admin, id: colleague.id, role: "ADMIN")

    expect(graphql("{ viewer { canManageMembers } }", token:).dig("data", "viewer", "canManageMembers")).to be(true)
  end

  %w[viewer cs cre].each do |role|
    it "does not let a #{role} change roles, including their own" do
      member = create_member(role:, organization: admin.organization)

      graphql(update_role, as: member, id: member.id, role: "ADMIN")

      expect(error_codes).to eq([ "FORBIDDEN" ])
      expect(member.reload.role).to eq(role)
    end
  end

  it "treats a member of another organization exactly like one that does not exist" do
    graphql(update_role, as: admin, id: outsider.id, role: "ADMIN")
    another_organization = response.parsed_body
    graphql(update_role, as: admin, id: 0, role: "ADMIN")

    expect(error_codes).to eq([ "NOT_FOUND" ])
    expect(another_organization).to eq(response.parsed_body)
    expect(outsider.reload).to be_cs
  end

  it "keeps at least one admin" do
    graphql(update_role, as: admin, id: admin.id, role: "CS")

    expect(error_codes).to eq([ "LAST_ADMIN" ])
    expect(admin.reload).to be_admin
  end
end
