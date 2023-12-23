<template>
	<view>
		<view class="uni-flex uni-row" style="-webkit-flex-wrap: wrap;flex-wrap: wrap;">
			<view class="flex-item" v-for="(item,index) in app_list" :key="index">
				
				<view class="app" @tap="navigateTo(item.path)">
					<view v-if="false">
						<uni-badge class="uni-badge-left-margin" text="new" absolute="rightTop" :offset="[-25, 0]" size="small">
							<view >{{ item.name }}</view>
						</uni-badge>
					</view>
					<view v-else>
						<view >{{ item.name }}</view>
					</view>
				</view>

			</view>
		</view>
	</view>
</template>

<script>
import { app_list } from "../app/index.ts"

	export default {
		
		data() {
			return {
				app_list: app_list
			}
		},
		methods: {
			navigateTo(path) {
				uni.navigateTo({
					url: "../app/" + path
				})
				// uni.redirectTo({
				// 	url: "../default/index2"
				// });
				// uni.redirectTo({
				// 	url: path
				// });
			}
		}
	}
</script>

<style>
	.flex-item {
		width: 33.3%;
		height: 150rpx;
		margin-top: 10px;
		float: left;
		
		text-align: center;
		line-height: 160rpx;
	}
	
	.app {
		border: 1rpx solid #000;
		margin: 10rpx;
		background-color: #ebebeb;
		text-align: center;
		color: #777;
		font-size: 26rpx;
		border-radius: 3%;
	}
</style>
