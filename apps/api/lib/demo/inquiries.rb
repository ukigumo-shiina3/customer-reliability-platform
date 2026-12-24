module Demo
  # Fictional inquiries: a history of ordinary ones, and those that belong to the stories.
  class Inquiries
    ORDINARY = [
      [ "how_to", "休暇申請を取り消したい", "提出した休暇申請を取り消す方法を教えてください。",
        "申請一覧で対象の申請を開き、「取り消す」を押してください。承認後の場合は、承認者に差し戻しを依頼してください。" ],
      [ "setup", "祝日の設定について", "会社独自の休日を登録できますか。",
        "「勤務ルール」の「休日」から追加できます。登録すると、翌日の集計から反映されます。" ],
      [ "permission", "部下の勤怠が見られません", "新しい課長が、部下の勤怠を見られません。",
        "課長の方に「承認者」の権限を付けると表示されます。管理者の方が設定できます。" ],
      [ "data", "集計レポートの残業時間が合わない", "手元の計算とレポートの残業時間が合いません。",
        "レポートは15分単位で切り捨てています。「勤務ルール」の「端数処理」で変更できます。" ],
      [ "documentation", "締め処理の手順書はありますか", "月次の締めを初めて担当します。手順の説明はありますか。",
        "ヘルプの「月次の締め処理」に手順があります。締める前に、未承認の申請がないかをご確認ください。" ],
      [ "request", "打刻忘れを通知してほしい", "打刻を忘れた人に自動で知らせる機能がほしいです。",
        "ご要望として開発チームに共有しました。現在は「未打刻の一覧」から確認できます。" ],
      [ "how_to", "レポートをExcelで開くと文字化けする", "出力したCSVをExcelで開くと文字が読めません。",
        "出力画面で文字コードを「Shift_JIS」にすると、Excelでそのまま開けます。" ]
    ].freeze

    def initialize(organization, now:)
      @organization = organization
      @now = now
      @customers = organization.customer_accounts.order(:external_id).to_a
    end

    def create
      return if @organization.inquiries.exists?

      Inquiry.transaction do
        ordinary
        if customer("hinata-101")
          stories
          earlier_investigation
          improvements
        end
      end
    end

    private

    # Resolved after a few hours to a few days; the same on every run.
    def ordinary
      healthy = @customers.reject { |customer| customer.external_id.match?(/-1\d\d\z/) }
      (1..18).each do |index|
        category, subject, body, answer = ORDINARY[index % ORDINARY.size]
        at = working_hours(@now - (index * 3).days, index)
        inquiry = receive(healthy[index % healthy.size], category:, subject:, body:, at:)
        next if index == 1

        inquiry.reply!(staff, answer, at: at + (1 + index % 5).hours)
        inquiry.confirm_resolved!(at: at + (6 + index * 7 % 60).hours) unless index % 9 == 0
      end
    end

    def stories
      onboarding_trouble
      receive(customer("hinata-102"), category: "defect", subject: "従業員のCSVを取り込めない",
        body: "何度試しても従業員のCSVが取り込めません。昨日も今日も失敗しました。急いでいます。",
        request_id: "req-hinata-102-import-4", at: @now - 2.hours)
      receive(customer("hinata-103"), category: "defect", subject: "月次の締めが終わらない",
        body: "今朝、月次の締め処理が失敗したと表示されました。本日中に給与の担当へ渡す必要があります。",
        request_id: "req-hinata-103-closing-2", at: @now - 6.hours)
      receive(customer("hinata-105"), category: "api", subject: "社員一覧のAPIがときどき失敗する",
        body: "自社のシステムから社員一覧を取得すると、半分くらい失敗します。今朝からです。",
        at: @now - 4.hours).reply!(staff, "ご連絡ありがとうございます。こちらでも失敗を確認しました。原因を調べています。", at: @now - 3.hours)
    end

    # The same difficulty three times: the first two answers did not remove its cause.
    def onboarding_trouble
      little = customer("hinata-101")
      first = receive(little, category: "setup", subject: "勤務ルールの設定がわからない",
        body: "勤務ルールの画面で、どれを選べばよいかわかりません。", at: @now - 26.days)
      first.reply!(staff, "ヘルプの「勤務ルールの設定」をご覧ください。", at: @now - 25.days)
      first.confirm_resolved!(at: @now - 24.days)
      second = receive(little, category: "setup", subject: "シフト制の設定方法",
        body: "シフト制の場合の勤務ルールを教えてください。", at: @now - 18.days)
      second.reply!(staff, "「変形労働時間制」を選んでください。", at: @now - 17.days)
      second.confirm_resolved!(at: @now - 17.days + 2.hours)
      third = receive(little, category: "setup", subject: "設定が途中で止まっている",
        body: "変形労働時間制を選びましたが、次の「単位期間」で何を入れるかわからず、止まっています。", at: @now - 12.days)
      third.add_note!(staff, "同じ画面で3回目の質問。説明が足りていないかもしれない。", at: @now - 11.days)
    end

    # How the same failure was dealt with last time.
    def earlier_investigation
      cre = @organization.memberships.cre.first
      # Entries need an author, and accounts are made by db/seeds.rb.
      return unless cre

      at = @now - 32.days
      investigation = @organization.investigations.create!(
        customer_account: customer("hinata-103"), assignee: cre, request_id: "req-hinata-103-closing-1",
        title: "月次の締め処理が時間切れで失敗した", created_at: at
      )
      {
        fact: "他の処理が勤怠データを使用中で、30秒待っても締め処理を始められなかった。処理した件数は0件。",
        hypothesis: "同じ時刻の一括取り込みが、勤怠データを使用していたのではないか。",
        check: "取り込みの完了後に締め処理を再実行し、40件すべて成功した。重複した集計がないことも確認した。"
      }.each_with_index do |(kind, body), index|
        investigation.entries.create!(organization: @organization, membership: cre, kind:, body:, created_at: at + (index + 1) * 15.minutes)
      end
      investigation.update!(
        cause: "一括取り込みと締め処理が同じ時刻に重なり、締め処理が時間切れになった。",
        remedy: "取り込みの完了を確認してから、締め処理を再実行した。",
        prevention: "取り込み中は、締め処理の開始を待たせる。",
        concluded_at: at + 1.hour, updated_at: at + 1.hour
      )
      articles(cre, investigation, at: at + 2.hours)
    end

    def improvements
      @organization.improvements.create!(
        title: "勤務ルールの画面に、選び方の例を出す", kind: "ui", priority: "high", status: "in_progress", category: "setup",
        expected_effect: "勤務ルールの設定についての問い合わせが減る。いまは、ヘルプを案内しても同じ質問が繰り返されている。"
      )
      @organization.improvements.create!(
        title: "よくある操作のFAQを追加した", kind: "faq", priority: "medium", status: "done", done_on: @now.to_date - 30, category: "how_to",
        expected_effect: "操作方法の問い合わせが減る。"
      )
    end

    def articles(author, investigation, at:)
      [
        { audience: "internal", category: "defect", title: "月次の締め処理が時間切れで失敗したとき", investigation:,
          body: "LockWaitTimeoutErrorで失敗した場合は、同じ時刻に一括取り込みが動いていないかを確認する。\n\n" \
                "1. 取り込みが終わっていることを確認する。\n2. 処理できた件数が0件であることを確認する。\n3. 締め処理を再実行する。" },
        { audience: "customer", category: "setup", title: "変形労働時間制の「単位期間」の決め方",
          body: "「単位期間」には、労働時間を平均する期間を入れます。1か月ごとにシフトを決めている場合は「1か月」を選んでください。\n\n" \
                "あとから変更できます。変更は次の期間から反映されます。" },
        { audience: "customer", category: "permission", title: "部下の勤怠を見られるようにする",
          body: "管理者の方が、「メンバー」から対象の方を選び、「承認者」の権限を付けてください。付けた直後から、部下の勤怠が表示されます。" }
      ].each { |article| @organization.articles.create!(author:, published_at: at, created_at: at, updated_at: at, **article) }
    end

    def receive(customer_account, at:, **attributes)
      Inquiry.receive!(organization: @organization, customer_account:, requester_name: "#{customer_account.name} ご担当者", at:, **attributes)
    end

    def working_hours(time, index)
      time.beginning_of_day + (9 + index % 8).hours
    end

    def customer(external_id)
      @customers.find { |customer| customer.external_id == external_id }
    end

    def staff
      @staff ||= @organization.memberships.cs.first || @organization.memberships.first
    end
  end
end
