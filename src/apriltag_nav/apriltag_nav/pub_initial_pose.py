#!/usr/bin/env python3
"""Publish a single initial pose message to the /initialpose topic."""

from geometry_msgs.msg import PoseWithCovarianceStamped

import rclpy
from rclpy.node import Node


class InitialPosePublisher(Node):
    """A node that publishes a single initial pose message."""

    def __init__(self):
        """Initialize the InitialPosePublisher node."""
        super().__init__('initial_pose_publisher')
        self.publisher = self.create_publisher(
            PoseWithCovarianceStamped, '/initialpose', 10
        )

    def publish_initial_pose(self):
        """Publish the initial pose message and wait for subscribers."""
        while self.publisher.get_subscription_count() == 0:
            self.get_logger().info('Waiting for subscribers...')
            rclpy.sleep_once(timeout_sec=0.5, context=self.get_context())

        msg = PoseWithCovarianceStamped()
        msg.header.stamp = self.get_clock().now().to_msg()
        msg.header.frame_id = 'map'

        msg.pose.pose.position.x = 0.0
        msg.pose.pose.position.y = 0.0
        msg.pose.pose.position.z = 0.0

        msg.pose.pose.orientation.x = 0.0
        msg.pose.pose.orientation.y = 0.0
        msg.pose.pose.orientation.z = 0.0
        msg.pose.pose.orientation.w = 1.0

        msg.pose.covariance = [0.0] * 36

        self.publisher.publish(msg)
        self.get_logger().info('Initial pose published successfully')


def main():
    """Entry point for the initial pose publisher script."""
    rclpy.init()
    node = InitialPosePublisher()
    try:
        node.publish_initial_pose()
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
