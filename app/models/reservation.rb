class Reservation < ApplicationRecord
  validates :people, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :start_at, presence: true, comparison: { less_than: :end_at }
  validates :end_at, presence: true, comparison: { greater_than: :start_at }
  validates :people, presence: true, numericality: { greater_than_or_equal_to: 1 }
  validate :min_start_chk
  validate :min_end_chk
  validate :sec_chk
  validate :time_chk
  validate :rsv_start_chk
  validate :rsv_end_chk
  validate :rsv_date_chk
  validate :time_series_chk, on: :create
  validate :people_chk

  enum :status, { reserved: 0, cancelled: 1 }

  belongs_to :room
  belongs_to :user

  def min_start_chk
    return if start_at.blank?
    errors.add(:start_at, "は「00分」か「30分」ちょうどを指定してください") unless [0, 30].include?(start_at.min)
  end

  def min_end_chk
    return if end_at.blank?
    errors.add(:end_at, "「00分」か「30分」ちょうどを指定してください") unless [0, 30].include?(end_at.min)
  end

  def sec_chk
    return if start_at.blank? || end_at.blank?
    errors.add(:start_at, "には秒を入れないでください") unless start_at.sec == 0
    errors.add(:end_at,"には秒を入れないでください") unless end_at.sec == 0
  end

  def time_chk
    return if start_at.blank? || end_at.blank?
    errors.add(:end_at, "1回の予約は4時間以内で設定してください") if end_at - start_at > 4.hours
  end

  def rsv_start_chk
    return if start_at.blank?
    errors.add(:start_at, "は9:00以降で設定してください") if start_at < start_at.change(hour: 9)
  end

  def rsv_end_chk
    return if end_at.blank?
    errors.add(:end_at, "は21:00以前で設定してください") if end_at > end_at.change(hour: 21)
  end

  def rsv_date_chk
    return if start_at.blank? || end_at.blank?
      errors.add(:end_at, "日をまたぐ予約はできません") if end_at.day - start_at.day > 0
  end

  def time_series_chk
    return if start_at.blank?
    errors.add(:start_at, "は今より前では設定できません") if start_at < Time.current
  end

  def people_chk
    return if people.blank? || room.blank?
      errors.add(:people, "は定員までの人数を指定してください") if people > room.capacity
  end
end
