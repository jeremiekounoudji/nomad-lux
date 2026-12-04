import React from 'react';
import {
  Card,
  CardHeader,
  CardBody,
  CardFooter,
  Avatar,
  Button,
  Divider,
  Dropdown,
  DropdownTrigger,
  DropdownMenu,
  DropdownItem,
} from '@heroui/react';
import { MoreVertical, Flag, Trash2, Pencil } from 'lucide-react';
import { useTranslation } from '../../lib/stores/translationStore';
import StarRating from './StarRating';
import { ReviewWithUser } from '../../interfaces/Review';
import { useReviewStore } from '../../lib/stores/reviewStore';
import { useAuthStore } from '../../lib/stores/authStore';

interface ReviewCardProps {
  review: ReviewWithUser;
  onEdit?: () => void;
  onDelete?: () => void;
  onReport?: () => void;
  showActions?: boolean;
  className?: string;
}

const ReviewCard: React.FC<ReviewCardProps> = ({
  review,
  onEdit,
  onDelete,
  onReport,
  showActions = false,
  className = '',
}) => {
  const { t } = useTranslation(['review', 'common']);
  const { user } = useAuthStore();
  const { canEditReview, canDeleteReview } = useReviewStore();

  const formatDate = (dateString: string) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
    });
  };

  const getReviewTypeLabel = () => {
    switch (review.review_type) {
      case 'guest_to_host':
        return t('review.reviewType.guestToHost');
      case 'host_to_guest':
        return t('review.reviewType.hostToGuest');
      case 'property':
        return t('review.reviewType.property');
      default:
        return review.review_type;
    }
  };

  const getReviewerName = () => {
    return review.reviewer_display_name || review.reviewer_name || 'Anonymous';
  };

  return (
    <Card className={`h-full border border-gray-200 shadow-sm ${className}`}>
      <CardHeader className="justify-between">
        <div className="flex gap-3">
          <Avatar
            src={review.reviewer_avatar}
            name={getReviewerName()}
            size="md"
            className="shrink-0 ring-2 ring-gray-100"
          />
          <div className="flex flex-col items-start justify-center gap-1">
            <div className="flex items-center gap-2">
              <h4 className="max-w-[200px] truncate text-small font-semibold leading-none text-gray-900">
                {getReviewerName()}
              </h4>
            </div>
            <div className="flex flex-col gap-1">
              <span className="text-xs text-gray-500">{formatDate(review.created_at)}</span>
            </div>
          </div>
        </div>

        {/* Actions Menu */}
        {showActions && (onEdit || onDelete || onReport) && (
          <Dropdown placement="bottom-end">
            <DropdownTrigger>
              <Button
                isIconOnly
                size="sm"
                variant="light"
                className="text-gray-400 hover:bg-gray-50 hover:text-gray-600"
                aria-label={t('review.reviewCard.report')}
              >
                <MoreVertical className="size-4" />
              </Button>
            </DropdownTrigger>
            <DropdownMenu aria-label={t('review.reviewCard.report')}>
              {onEdit ? (
                <DropdownItem
                  key="edit"
                  startContent={<Pencil className="size-4" />}
                  onPress={onEdit}
                >
                  {t('review.editReview')}
                </DropdownItem>
              ) : null}
              {onDelete ? (
                <DropdownItem
                  key="delete"
                  color="danger"
                  className="text-danger"
                  startContent={<Trash2 className="size-4" />}
                  onPress={onDelete}
                >
                  {t('review.deleteReview')}
                </DropdownItem>
              ) : null}
              {onReport ? (
                <DropdownItem
                  key="report"
                  startContent={<Flag className="size-4" />}
                  onPress={onReport}
                >
                  {t('review.reviewCard.report')}
                </DropdownItem>
              ) : null}
            </DropdownMenu>
          </Dropdown>
        )}
      </CardHeader>

      <Divider />

      <CardBody className="flex-1 px-3 py-0 text-small text-gray-600">
        {/* Rating */}
        <div className="mb-3">
          <StarRating rating={review.rating} size="sm" readonly={true} showLabel={true} />
        </div>

        {/* Review Text */}
        <p className="line-clamp-4 text-left leading-relaxed text-gray-700">{review.review_text}</p>
      </CardBody>

      <Divider />

      <CardFooter className="gap-3 p-3">
        <div className="flex items-center gap-4">
          <button
            type="button"
            className="text-xs font-medium text-gray-500 transition-colors duration-200 hover:text-main"
          >
            {t('review.reviewCard.helpful')}
          </button>

          {onReport && (
            <button
              type="button"
              onClick={onReport}
              className="flex items-center gap-1 text-xs font-medium text-gray-500 transition-colors duration-200 hover:text-red-600"
            >
              <Flag className="size-3" />
              {t('review.reviewCard.report')}
            </button>
          )}
        </div>

        {/* Review Category */}
        <div className="ml-auto flex items-center gap-2">
          <span className="rounded-full border border-main/20 bg-main/10 px-2 py-1 text-xs font-medium text-main">
            {getReviewTypeLabel()}
          </span>
        </div>

        {/* Action Buttons */}
        {showActions && (
          <div className="ml-auto flex items-center gap-2">
            {onEdit && canEditReview(review) && (
              <Button
                size="sm"
                className="border-0 bg-main text-white shadow-sm hover:bg-main/90"
                onPress={onEdit}
              >
                {t('common.buttons.edit')}
              </Button>
            )}

            {onEdit && !canEditReview(review) && (
              <span className="rounded-full bg-gray-50 px-3 py-1 text-xs italic text-gray-400">
                {t('review.reviewCard.editingExpired')}
              </span>
            )}

            {onDelete && canDeleteReview(review, user?.id) && (
              <Button
                size="sm"
                className="border-0 bg-red-500 text-white shadow-sm hover:bg-red-600"
                onPress={onDelete}
                startContent={<Trash2 className="size-3" />}
              >
                {t('common.buttons.delete')}
              </Button>
            )}
          </div>
        )}
      </CardFooter>
    </Card>
  );
};

export default ReviewCard;
